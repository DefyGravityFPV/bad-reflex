"""Create the original mono sounds for Bad Reflex illustrations and fights."""

import argparse
from array import array
from math import exp, pi, sin
from pathlib import Path
from random import Random
import sys
import wave


RATE = 32000
RUNTIME = Path(__file__).resolve().parent.parent / "sd" / "SCRIPTS" / "BadReflex"


class Cue:
    def __init__(self, duration):
        self.samples = [0.0] * round(duration * RATE)
        self.random = Random(161)

    def tone(self, start, duration, level, first_hz, last_hz=None, decay=3, metal=0):
        last_hz = first_hz if last_hz is None else last_hz
        slope = (last_hz - first_hz) / duration
        first = round(start * RATE)
        length = round(duration * RATE)
        for index in range(length):
            t = index / RATE
            phase = 2 * pi * t * (first_hz + slope * t / 2)
            timbre = sin(phase) + metal * (0.66 * sin(2.36 * phase) + 0.34 * sin(3.83 * phase))
            envelope = min(t / 0.015, (duration - t) / 0.08, 1) * exp(-decay * t / duration)
            self.samples[first + index] += level * timbre * envelope

    def noise(self, start, duration, level, cutoff, highpass=0.0, flutter=0):
        first = round(start * RATE)
        length = round(duration * RATE)
        high_mix = 1 - exp(-2 * pi * cutoff / RATE)
        low_mix = 1 - exp(-2 * pi * highpass / RATE)
        high, low = 0.0, 0.0
        for index in range(length):
            t = index / RATE
            high += (self.random.uniform(-1, 1) - high) * high_mix
            low += (high - low) * low_mix
            envelope = min(t / min(0.04, duration / 3), 1) * (1 - t / duration) ** 1.35
            pulse = (0.63 + 0.37 * sin(2 * pi * flutter * t)) if flutter else 1
            self.samples[first + index] += level * (high - low) * envelope * pulse

    def reflect(self, milliseconds, level):
        delay = round(milliseconds * RATE / 1000)
        for index in range(len(self.samples) - 1, delay - 1, -1):
            self.samples[index] += self.samples[index - delay] * level

    def write(self, name, stem="scene", destination=RUNTIME, peak_level=8800):
        peak = max(map(abs, self.samples))
        gain = min(32767, peak_level / peak)
        pcm = array("h", (round(value * gain) for value in self.samples))
        if sys.byteorder != "little":
            pcm.byteswap()
        with wave.open(str(destination / f"{stem}-{name}.wav"), "wb") as output:
            output.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            output.writeframes(pcm.tobytes())


def render_scenes():
    # Rain and a dying transformer.
    cue = Cue(1.36)
    cue.noise(0, 1.35, 0.27, 2500, 320, 8)
    cue.tone(0.06, 1.20, 0.14, 97, 58, metal=0.34)
    cue.noise(0.17, 0.22, 0.31, 4800, 1900, 34)
    cue.write("city")

    # A wing displaces the air as the fuse rings against glass.
    cue = Cue(1.14)
    cue.noise(0, 0.77, 0.37, 1000, 180, 6)
    cue.tone(0.17, 0.43, 0.20, 315, 173, metal=0.78)
    cue.tone(0.38, 0.75, 0.25, 1220, 1186, metal=0.42)
    cue.write("theft")

    # A key turns and an elevator arrives behind the front desk.
    cue = Cue(1.33)
    cue.tone(0.05, 0.39, 0.26, 679, 642, metal=0.86)
    cue.noise(0.15, 0.30, 0.35, 2700, 950, 12)
    cue.tone(0.40, 0.75, 0.25, 132, 96, metal=0.24)
    cue.tone(0.60, 0.70, 0.14, 419, metal=0.32)
    cue.write("clerk")

    cue = Cue(1.56)
    cue.tone(0.03, 1.51, 0.33, 108, 105, decay=2, metal=1.17)
    cue.tone(0.05, 1.30, 0.17, 322, decay=3.8, metal=0.55)
    cue.noise(0.10, 0.75, 0.12, 680, 40)
    cue.write("bell")

    # Bubbles and the first room's half-submerged air.
    cue = Cue(1.48)
    cue.noise(0.02, 1.40, 0.34, 740, 33, 9)
    for offset, frequency in ((0.08, 136), (0.28, 183), (0.52, 164), (0.79, 239)):
        cue.tone(offset, 0.45, 0.22, frequency, frequency * 1.45, decay=6)
    cue.write("flood")

    cue = Cue(1.15)
    cue.noise(0, 0.88, 0.36, 2150, 700, 12)
    cue.tone(0.13, 0.41, 0.24, 810, 768, metal=1.28)
    cue.tone(0.39, 0.68, 0.13, 520, 405, metal=0.63)
    cue.write("coat")

    # Rail clacks and a muffled train horn.
    cue = Cue(1.56)
    for offset in (0.02, 0.14, 0.37, 0.49):
        cue.noise(offset, 0.15, 0.31, 2600, 330)
    cue.tone(0.42, 1.06, 0.20, 264, 231, metal=0.26)
    cue.tone(0.45, 0.97, 0.15, 353, 307, metal=0.18)
    cue.write("conductor")

    cue = Cue(1.51)
    cue.tone(0.05, 1.38, 0.25, 310, 249, decay=1.8, metal=0.17)
    cue.tone(0.22, 1.23, 0.10, 521, 483, decay=2.3)
    cue.noise(0.09, 1.25, 0.17, 890, 200, 7)
    cue.write("moon")

    # A curtain is hauled up by old stage machinery.
    cue = Cue(1.54)
    cue.noise(0.02, 1.44, 0.41, 1400, 130, 13)
    cue.tone(0.04, 1.41, 0.22, 79, 132, metal=0.31)
    cue.tone(0.46, 0.81, 0.16, 505, 330, metal=0.9)
    cue.write("dawn")

    cue = Cue(1.31)
    cue.noise(0.03, 1.26, 0.52, 2100, 750, 19)
    cue.noise(0.20, 0.98, 0.35, 3850, 850, 11)
    cue.tone(0.15, 0.97, 0.12, 194, 170, metal=0.42)
    cue.write("moths")

    cue = Cue(1.22)
    cue.noise(0.03, 0.22, 0.34, 3750, 1600)
    cue.noise(0.31, 0.66, 0.38, 2050, 450, 19)
    cue.tone(0.18, 0.98, 0.23, 670, 232, metal=0.44)
    cue.write("unmaker")

    # An overloaded spotlight tries to strike.
    cue = Cue(1.49)
    cue.noise(0.01, 1.32, 0.33, 2400, 245, 26)
    cue.tone(0.02, 1.40, 0.19, 96, 57, metal=1.11)
    cue.tone(0.40, 0.79, 0.19, 266, 619, metal=0.68)
    cue.write("sun")

    cue = Cue(1.58)
    cue.noise(0.02, 0.24, 0.23, 5700, 1700)
    cue.noise(0.24, 1.28, 0.20, 3500, 510, 4)
    cue.tone(0.20, 1.24, 0.20, 294, decay=2, metal=0.17)
    cue.tone(0.34, 1.21, 0.15, 440, decay=2.1)
    cue.tone(0.52, 1.04, 0.12, 587, decay=2.2)
    cue.write("window")


def render_fight(destination):
    # A bow draws across two differently sized glass rims. Keep this below speech.
    cue = Cue(0.295)
    cue.tone(0.004, 0.237, 0.26, 364, 416, decay=2.6, metal=1.05)
    cue.tone(0.029, 0.213, 0.11, 648, 615, decay=2.1, metal=0.26)
    cue.noise(0.014, 0.221, 0.12, 2650, 650, 11)
    cue.reflect(31, 0.23)
    cue.write("pattern", "effect", destination, peak_level=5200)

    # A short breath with two resonant knocks marks the moving boundary.
    cue = Cue(0.274)
    cue.noise(0.003, 0.214, 0.46, 1950, 190, 21)
    cue.tone(0.004, 0.161, 0.32, 196, 143, decay=4.9, metal=0.67)
    cue.tone(0.053, 0.150, 0.19, 338, 266, decay=4.6, metal=0.83)
    cue.reflect(38, 0.18)
    cue.write("guard", "effect", destination, peak_level=7500)

    # A quiet glass bell blooms as the circle accumulates charge.
    cue = Cue(0.258)
    cue.tone(0.001, 0.214, 0.34, 533, 530, decay=4.2, metal=0.66)
    cue.tone(0.006, 0.187, 0.10, 1120, 1078, decay=5.4, metal=0.15)
    cue.noise(0.003, 0.087, 0.079, 3700, 1050)
    cue.reflect(29, 0.24)
    cue.write("charge", "effect", destination, peak_level=6600)

    cue = Cue(0.304)
    cue.tone(0, 0.248, 0.42, 151, 67, decay=4.3, metal=0.58)
    cue.noise(0.002, 0.086, 0.47, 3250, 630)
    cue.noise(0.018, 0.228, 0.25, 970, 155, 10)
    cue.reflect(36, 0.24)
    cue.write("hit", "effect", destination, peak_level=9400)

    # Three fading mallets spill over a ringing minor sixth.
    cue = Cue(0.613)
    for offset, duration, pitch, level in (
        (0.001, 0.472, 349.23, 0.35), (0.061, 0.468, 523.25, 0.25), (0.130, 0.411, 830.61, 0.17)
    ):
        cue.tone(offset, duration, level, pitch, decay=3.25, metal=0.53)
    cue.noise(0.061, 0.406, 0.10, 1230, 220, 8)
    cue.reflect(39, 0.25)
    cue.reflect(21, 0.11)
    cue.write("clear", "effect", destination, peak_level=9000)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fight", nargs="?", type=Path, const=RUNTIME,
                        help="render the fight effects into the runtime or a given directory")
    args = parser.parse_args()
    if args.fight:
        args.fight.mkdir(parents=True, exist_ok=True)
        render_fight(args.fight)
    else:
        render_scenes()
