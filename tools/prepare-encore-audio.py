"""Render the original chapter 2 and 3 voices, scene stings, and lane sounds."""

import argparse
import importlib.util
from pathlib import Path
import sys


def load_source(name, filename):
    path = Path(__file__).with_name(filename)
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


sound = load_source("encore_sound", "prepare-scene-audio.py")
speech = load_source("encore_speech", "prepare-callout-voices.py")
speech.VOICES.update({
    "choir": speech.Voice(117, 0.94, 0.33, 0.64, 0.071, 0.013, 7, 22,
                          ((0.028, 0.15, 1550), (0.079, 0.10, 940), (0.148, 0.08, 630))),
    "fuse": speech.Voice(161, 1.12, 0.42, 0.71, 0.143, 0.021, 22, 46,
                         ((0.018, -0.12, 3140), (0.061, 0.15, 1900), (0.122, 0.08, 980))),
})

SCENES = {
    "bellmouth": ("choir", "LISTEN", "L52 IH125 S108 AH102 N63", (130.81, 196.00, 311.13)),
    "wax-usher": ("choir", "MASK", "M61 AE175 S91 K66", (123.47, 185.00, 293.66)),
    "organ": ("choir", "TONGUES", "T55 AH154 NG92 Z98", (146.83, 220.00, 277.18)),
    "widow": ("choir", "ECHO", "EH157 K65 OH141 UW66", (110.00, 164.81, 261.63)),
    "porcelain": ("choir", "MIRROR", "M65 IH149 R63 AH102 R85", (164.81, 233.08, 293.66)),
    "knock": ("choir", "KNOCK", "N79 AA178 K86", (98.00, 146.83, 261.63)),
    "chairs": ("choir", "EMPTY", "EH141 M64 P66 T54 IY148", (130.81, 174.61, 293.66)),
    "minute-eater": ("choir", "STILL", "S83 T44 IH168 L83", (110.00, 155.56, 233.08)),
    "clock": ("choir", "AGAIN", "AH145 G59 EH169 N65", (116.54, 174.61, 261.63)),
    "end2": ("choir", "HUSH", "H71 AH156 SH96", (130.81, 196.00, 329.63)),
    "teeth": ("fuse", "UNFOLD", "AH110 N51 F74 OH148 UW50 L58 D56", (92.50, 138.59, 293.66)),
    "stairwell": ("fuse", "BREATHE", "B54 R63 IY205 D68", (104.00, 147.00, 312.00)),
    "lantern-eel": ("fuse", "GLIDE", "G60 L48 AA153 IH64 D72", (103.83, 155.56, 349.23)),
    "cabinet": ("fuse", "OPEN", "OH142 UW43 P60 AH97 N74", (82.41, 138.59, 293.66)),
    "winder": ("fuse", "WIND", "W56 AA152 IH70 N49 D67", (98.00, 146.83, 311.13)),
    "glass-choir": ("fuse", "SING", "S82 IH158 NG98", (146.83, 207.65, 349.23)),
    "count-door": ("fuse", "COUNT", "K60 AA129 UW75 N50 T74", (97.99, 164.81, 329.63)),
    "seamstress": ("fuse", "STITCH", "S76 T54 IH139 T44 SH88", (110.00, 155.56, 277.18)),
    "audience": ("fuse", "BOW", "B60 AA152 UW125", (82.41, 155.56, 277.18)),
    "end3": ("fuse", "WAKE", "W54 EH128 IH71 K71", (98.00, 196.00, 392.00)),
    "finish-1": ("choir", "HOME", "H68 OH167 UW51 M83", (130.81, 196.00, 349.23)),
    "finish-2": ("choir", "QUIET", "K50 W47 AA122 IH63 AH90 T67", (116.54, 174.61, 349.23)),
    "finish-3": ("fuse", "MORNING", "M72 AO149 R75 N60 IH133 NG83", (98.00, 196.00, 440.00)),
}

LESSONS = {
    "lesson-watch": speech.Cue("WATCH", "choir", "W62 AA174 T44 SH78"),
    "lesson-play": speech.Cue("READY", "choir", "R62 EH124 D54 IY142"),
}


def scene(destination, name, voice, word, phonemes, chord):
    choir = voice == "choir"
    cue = sound.Cue(2.70)
    cue.noise(0.02, 2.44, 0.17 if choir else 0.25, 1150 if choir else 3600, 190, 3.5)
    for index, frequency in enumerate(chord):
        start = 0.08 + index * 0.26
        descent = frequency * (0.995 if choir else 0.92)
        cue.tone(start, 1.87, 0.105, frequency, descent, decay=1.5, metal=0.44 if choir else 0.91)
        cue.tone(start + 0.11, 1.47, 0.065, frequency * 2, descent * 2.02, decay=2.8, metal=0.29)
    cue.reflect(79, 0.21)
    cue.reflect(137, 0.13)
    voice_clip = speech.render(speech.Cue(word, voice, phonemes))
    offset = round(0.54 * sound.RATE)
    for index, value in enumerate(voice_clip):
        cue.samples[offset + index] += 0.54 * value / 32768
    cue.write(name, "encore", destination, 20500)


def lane(destination, number, frequency):
    cue = sound.Cue(0.30)
    cue.tone(0.005, 0.27, 0.34, frequency, decay=2.1, metal=0.32)
    cue.tone(0.008, 0.23, 0.16, frequency * 2.012, decay=3.5, metal=0.52)
    cue.noise(0.008, 0.07, 0.15, 4600, 1600)
    cue.reflect(31, 0.16)
    cue.write(f"lane-{number}", "encore", destination, 12500)


def response(destination, name, tones, level, texture):
    cue = sound.Cue(0.66)
    for index, (first, last) in enumerate(tones):
        cue.tone(0.01 + 0.08 * index, 0.44, 0.28, first, last, decay=2.8, metal=texture)
    cue.noise(0.015, 0.24, 0.14, 1700, 340)
    cue.reflect(48, 0.20)
    cue.write(name, "encore", destination, level)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", nargs="?", type=Path, default=sound.RUNTIME)
    args = parser.parse_args()
    args.destination.mkdir(parents=True, exist_ok=True)
    for name, params in SCENES.items():
        scene(args.destination, name, *params)
    for name, prompt in LESSONS.items():
        speech.write_wave(args.destination / f"encore-{name}.wav", speech.render(prompt))
    for number, frequency in enumerate((261.63, 311.13, 392.00, 466.16), start=1):
        lane(args.destination, number, frequency)
    responses = {
        "incoming": (((223, 216), (357, 338)), 7600, 0.83),
        "reply": (((329.63, 329.63), (466.16, 466.16)), 10600, 0.27),
        "phrase": (((261.63, 261.63), (392, 392), (523.25, 523.25)), 10300, 0.41),
        "rewind": (((462, 241), (297, 173)), 11600, 0.62),
        "hit": (((96, 65), (174, 90)), 14800, 0.81),
        "clear": (((261.63, 261.63), (392, 392), (659.25, 661)), 15000, 0.55),
    }
    for name, params in responses.items():
        response(args.destination, name, *params)


if __name__ == "__main__":
    main()
