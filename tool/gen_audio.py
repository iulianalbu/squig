#!/usr/bin/env python3
"""Generate Squig's sound assets into assets/audio/ (stdlib only).

Everything is in D major pentatonic (B minor pentatonic shares the notes),
so any combination of sounds stays consonant.

  note_00..note_15.wav  glassy plucks, B2..B5 on the pentatonic scale
  shuffle_thud.wav      low pitch-dropping thump
  ambient_<theme>.wav   16 s seamless drones, one per level theme

Run from the repo root:  python3 tool/gen_audio.py
"""
import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
TAU = 2 * math.pi

# B2 D3 E3 F#3 A3 B3 D4 E4 F#4 A4 B4 D5 E5 F#5 A5 B5 (MIDI). Index 0 is B, index 1 is D.
SCALE_MIDI = [47, 50, 52, 54, 57, 59, 62, 64, 66, 69, 71, 74, 76, 78, 81, 83]


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def write_wav(name, samples, peak_db):
    peak = max(abs(s) for s in samples) or 1.0
    gain = 10 ** (peak_db / 20) / peak
    with wave.open(os.path.join(OUT, name), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(s * gain * 32767)) for s in samples))


def pluck(f, dur=1.4):
    # Fundamental rings longest; slightly inharmonic upper partials give a glass edge.
    partials = [(1.0, 1.0, 0.6), (2.0, 0.35, 0.25), (3.01, 0.12, 0.1), (5.4, 0.05, 0.04)]
    n = int(dur * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        s = sum(a * math.sin(TAU * f * r * t) * math.exp(-t / d)
                for r, a, d in partials if f * r < RATE / 2)
        s *= min(1.0, t / 0.004) * min(1.0, (n - i) / (0.05 * RATE))
        out.append(s)
    return out


def thud(dur=0.5):
    rng = random.Random(3)
    out, phase, lp = [], 0.0, 0.0
    for i in range(int(dur * RATE)):
        t = i / RATE
        phase += TAU * (45 + 70 * math.exp(-t / 0.08)) / RATE
        lp += 0.08 * (rng.uniform(-1, 1) - lp)  # one-pole low-passed noise for the impact
        s = math.sin(phase) * math.exp(-t / 0.15) + 0.6 * lp * math.exp(-t / 0.01)
        out.append(s * min(1.0, t / 0.002))
    return out


LOOP = 16.0  # seconds; every frequency below completes whole cycles in LOOP, so it loops seamlessly


def loop_hz(f):
    return round(f * LOOP) / LOOP


def drone(midis, lfo_hz, depth):
    voices = []
    for m in midis:
        f = loop_hz(hz(m))
        voices += [(f, 1.0), (f + 0.25, 0.6), (2 * f, 0.15)]  # +0.25 Hz twin: slow beating
    lfo = loop_hz(lfo_hz)
    out = []
    for i in range(int(LOOP * RATE)):
        t = i / RATE
        s = sum(a * math.sin(TAU * f * t) for f, a in voices)
        out.append(s * (1 - depth + depth * 0.5 * (1 + math.sin(TAU * lfo * t))))
    return out


THEMES = {
    # name: (MIDI voicing, LFO Hz, LFO depth); B-rooted voicings are the minor themes
    'classic': ([38, 45, 50], 0.125, 0.3),  # D open fifth
    'cyber': ([38, 45, 52], 0.5, 0.5),      # D sus2, pulsing
    'neon': ([38, 54, 57], 0.25, 0.35),     # D major, bright
    'ocean': ([35, 42, 50], 0.0625, 0.6),   # B minor, slow swell
    'jungle': ([35, 42, 57], 0.25, 0.4),    # B minor 7
    'desert': ([38, 45, 59], 0.0625, 0.3),  # D add6, still
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for i, m in enumerate(SCALE_MIDI):
        f = hz(m)
        write_wav(f'note_{i:02d}.wav', pluck(f), -3 + 3 * math.log2(220 / f) / 2)
    write_wav('shuffle_thud.wav', thud(), -3)
    for name, (midis, lfo, depth) in THEMES.items():
        write_wav(f'ambient_{name}.wav', drone(midis, lfo, depth), -6)


if __name__ == '__main__':
    main()
