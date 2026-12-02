"""Synthesize Bad Reflex's speech cues from original phoneme scores.

The source-filter synthesizer uses hand-authored phoneme scores and the
standard library in Python 3.9 or newer.
"""

import argparse
from array import array
from dataclasses import dataclass
import math
from pathlib import Path
import random
import sys
import wave


RATE = 32000
TAU = math.tau
VOWELS = {
    # F1, F2, F3 in Hz. Sonorants include softer, darker formants.
    "AA": (690, 1170, 2550), "AE": (705, 1660, 2470), "AH": (595, 1350, 2470),
    "AO": (500, 905, 2480), "EH": (555, 1810, 2570), "IH": (420, 1950, 2700),
    "IY": (295, 2270, 3150), "OH": (455, 970, 2470), "UH": (410, 1170, 2390),
    "UW": (315, 815, 2250), "L": (365, 1140, 2660), "M": (270, 1080, 2200),
    "N": (280, 1720, 2610), "NG": (275, 1870, 2360), "R": (365, 1270, 1730),
    "W": (285, 730, 2310),
}
SONORANTS = {"L": 0.68, "M": 0.52, "N": 0.56, "NG": 0.57, "R": 0.76, "W": 0.73}

# Two noise peaks, a relative level, and the proportion occupied by a closure.
# In a stop the short, bright release is heard after the closure.
NOISE = {
    "S": (5100, 6350, 0.50, 0.00), "SH": (2820, 3950, 0.57, 0.00),
    "F": (2050, 3980, 0.35, 0.00), "H": (1050, 1980, 0.31, 0.00),
    "Z": (4630, 6140, 0.43, 0.00), "ZH": (2450, 3600, 0.55, 0.00),
    "T": (3850, 5750, 0.55, 0.49), "D": (2610, 4010, 0.45, 0.53),
    "K": (1800, 3350, 0.61, 0.51), "G": (1730, 2570, 0.47, 0.50),
    "P": (1120, 3100, 0.51, 0.55), "B": (900, 2520, 0.43, 0.51),
}


@dataclass(frozen=True)
class Voice:
    base: float
    formants: float
    opening: float
    closing: float
    breath: float
    jitter: float
    attack: float
    fall: float
    reflected: tuple


VOICES = {
    # The desk intercom, something breathing under water, and a close chorus.
    "blackout": Voice(137, 0.99, 0.36, 0.60, 0.072, 0.015, 10, 29,
                      ((0.021, 0.11, 0.0), (0.049, -0.050, 0.0))),
    "flood": Voice(105, 0.92, 0.38, 0.67, 0.104, 0.024, 13, 22,
                   ((0.033, 0.21, 580), (0.082, 0.12, 445), (0.127, 0.06, 380))),
    "dawn": Voice(181, 1.065, 0.40, 0.73, 0.095, 0.008, 24, 43,
                  ((0.014, 0.13, 2800), (0.029, 0.10, 1850), (0.077, -0.055, 1200))),
}


@dataclass(frozen=True)
class Cue:
    word: str
    voice: str
    score: str


CUES = {
    # Numbers are milliseconds. Diphthongs move between adjacent vowel targets.
    "practice": Cue("HOLD", "blackout", "H63 OH142 UW44 L55 D72"),
    "stairs": Cue("STEPS", "blackout", "S64 T55 EH151 P53 S74"),
    "hall": Cue("WINDOW", "blackout", "W55 IH109 N57 D50 OH135 UW45"),
    "orbit": Cue("GLASS", "blackout", "G57 L58 AE166 S89"),
    "stamps": Cue("STAMP", "blackout", "S65 T51 AE152 M79 P68"),
    "ladders": Cue("RUNGS", "blackout", "R73 AH169 NG85 Z86"),
    "doors": Cue("SLIT", "blackout", "S80 L53 IH151 T70"),
    "bell": Cue("ECHO", "blackout", "EH145 K68 OH115 UW59"),
    "coats": Cue("HOOK", "flood", "H83 UH188 K77"),
    "conductor": Cue("OFFBEAT", "flood", "AO144 F65 B49 IY168 T70"),
    "tide": Cue("TIDE", "flood", "T63 AA121 IH72 D70"),
    "moths": Cue("WEDGE", "dawn", "W60 EH165 D36 ZH88"),
    "seam": Cue("SEAM", "dawn", "S82 IY192 M79"),
    "eclipse": Cue("SHADOW", "dawn", "SH98 AE143 D50 OH131 UW49"),
}


class Resonator:
    """A two-pole vocal-tract resonance with no source samples."""

    def __init__(self):
        self.last = self.previous = 0.0

    def tune(self, pitch, width):
        radius = math.exp(-math.pi * width / RATE)
        self.a = 2 * radius * math.cos(TAU * pitch / RATE)
        self.b = -(radius * radius)
        self.gain = 1 - self.a - self.b

    def sample(self, value):
        new = self.gain * value + self.a * self.last + self.b * self.previous
        self.previous, self.last = self.last, new
        return new


class BandPass:
    def __init__(self, pitch, quality):
        omega = TAU * pitch / RATE
        alpha = math.sin(omega) / (2 * quality)
        self.a = 2 * math.cos(omega) / (1 + alpha)
        self.b = -(1 - alpha) / (1 + alpha)
        self.gain = alpha / (1 + alpha)
        self.last_input = self.previous_input = self.last = self.previous = 0.0

    def sample(self, value):
        new = self.gain * (value - self.previous_input) + self.a * self.last + self.b * self.previous
        self.previous_input, self.last_input = self.last_input, value
        self.previous, self.last = self.last, new
        return new


def raised_cosine(position):
    return 0.5 - 0.5 * math.cos(math.pi * min(1.0, max(0.0, position)))


def envelope(index, length, attack, release):
    return raised_cosine(index / attack) * raised_cosine((length - 1 - index) / release)


def interpolate(left, right, weight):
    return tuple(a + (b - a) * weight for a, b in zip(left, right))


@dataclass
class Excitation:
    voice: Voice
    rng: random.Random
    length: int
    position: int = 0
    phase: float = 0.0
    last: float = 0.0

    def step(self):
        t = self.position / RATE
        progress = self.position / self.length
        contour = self.voice.attack * math.sin(math.pi * min(1, progress * 1.9))
        contour -= self.voice.fall * progress ** 1.65
        tremor = self.voice.jitter * (math.sin(53.9 * t) + 0.50 * math.sin(87.2 * t))
        pitch = (self.voice.base + contour) * (1 + tremor)
        self.phase = (self.phase + pitch / RATE) % 1.0
        self.position += 1
        if self.phase <= self.voice.opening:
            flow = raised_cosine(self.phase / self.voice.opening)
        elif self.phase < self.voice.closing:
            flow = 1 - raised_cosine((self.phase - self.voice.opening) / (self.voice.closing - self.voice.opening))
        else:
            flow = 0.0
        sample = (flow - self.last) * 16
        self.last = flow
        return sample


def normalized(sound, gain):
    rms = math.sqrt(sum(value * value for value in sound) / len(sound))
    return [value * gain / max(rms, 1e-8) for value in sound]


def vowel(state, phone, previous, following, length):
    voice = state.voice
    start, target, end = VOWELS.get(previous), VOWELS[phone], VOWELS.get(following)
    bws = (83, 108, 157, 231)
    tract = [Resonator() for _ in bws]
    sound = []
    for index in range(length):
        if index % 16 == 0:
            formants = target
            # Vowel-to-vowel motion is more pronounced than consonant transitions.
            if start and index < RATE * 0.020:
                weight = raised_cosine(index / (RATE * 0.020))
                formants = interpolate(interpolate(start, target, 0.55), target, weight)
            if end and index > length - RATE * 0.033:
                weight = raised_cosine((length - index) / (RATE * 0.033))
                formants = interpolate(interpolate(target, end, 0.60), target, weight)
            for resonator, pitch, bandwidth in zip(tract, (*formants, 3690), bws):
                resonator.tune(pitch * voice.formants, bandwidth)
        sample = state.step()
        sample += voice.breath * state.rng.uniform(-1, 1)
        for resonator in tract:
            sample = resonator.sample(sample)
        sound.append(sample * envelope(index, length, 148, 143))
    return normalized(sound, SONORANTS.get(phone, 1.0) * 0.265)


def consonant(state, phone, following, length):
    low, high, gain, closure_ratio = NOISE[phone]
    if phone == "H" and following in VOWELS:
        f1, f2, _ = VOWELS[following]
        low, high = f1 * 1.25, f2 * 1.08
    lower, upper = BandPass(low, 1.2), BandPass(high, 1.45)
    source = []
    vowel_source = []
    closure = int(closure_ratio * length)
    voicing = phone in {"Z", "ZH", "G", "D", "B"}
    for index in range(length):
        base = state.rng.uniform(-1, 1)
        jitter = state.step()
        shape = envelope(index - closure, length - closure, 63 if closure else 245, 210)
        color = 0.18 + 0.82 * math.exp(-6 * (index - closure) / (length - closure)) if closure and index >= closure else 1.0
        source.append((0.65 * lower.sample(base) + 0.54 * upper.sample(base)) * shape * color)
        if voicing:
            vowel_source.append(jitter * envelope(index, length, 245, 220))
    shaped = normalized(source, gain * 0.235)
    if voicing:
        buzz = normalized(vowel_source, 0.026 if closure else 0.058)
        shaped = [a + b for a, b in zip(shaped, buzz)]
    return shaped


def echo(sound, voice):
    tail = int(max(delay for delay, _, _ in voice.reflected) * RATE) + RATE // 60
    padding = RATE // 76
    mixed = [0.0] * padding + sound + [0.0] * tail
    for delay, level, cutoff in voice.reflected:
        at = padding + round(delay * RATE)
        last = 0.0
        amount = 1 - math.exp(-TAU * cutoff / RATE) if cutoff else 1.0
        for index, value in enumerate(sound):
            last += amount * (value - last)
            mixed[at + index] += last * level
    return mixed


def render(cue):
    phones = []
    for token in cue.score.split():
        end = next(index for index, char in enumerate(token) if char.isdigit())
        phones.append((token[:end], int(token[end:]) * RATE // 1000))
    voice = VOICES[cue.voice]
    state = Excitation(voice, random.Random(cue.word), sum(length for _, length in phones))
    dry = []
    for index, (phone, length) in enumerate(phones):
        previous = phones[index - 1][0] if index > 0 else None
        following = phones[index + 1][0] if index + 1 < len(phones) else None
        if phone in VOWELS:
            dry.extend(vowel(state, phone, previous, following, length))
        else:
            dry.extend(consonant(state, phone, following, length))
    mixed = [math.tanh(value * 1.45) for value in echo(dry, voice)]
    peak = max(abs(value) for value in mixed)
    return array("h", (round(value * 26000 / peak) for value in mixed))


def write_wave(path, samples):
    if sys.byteorder == "big":
        samples.byteswap()
    with wave.open(str(path), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        output.writeframes(samples.tobytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", nargs="?", type=Path,
                        default=Path(__file__).resolve().parents[1] / "sd" / "SCRIPTS" / "BadReflex")
    parser.add_argument("--cue", action="append", choices=CUES, help="render only the selected cue; repeat as needed")
    args = parser.parse_args()
    args.destination.mkdir(parents=True, exist_ok=True)
    for key in args.cue or CUES:
        cue = CUES[key]
        samples = render(cue)
        path = args.destination / f"voice-{key}.wav"
        write_wave(path, samples)
        print(f"{cue.voice:8s} {cue.word:7s} {len(samples) / RATE:.3f}s  {path}")


if __name__ == "__main__":
    main()
