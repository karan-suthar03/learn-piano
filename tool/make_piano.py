#!/usr/bin/env python3
"""Synthesise Learn Piano's piano samples and sound effects (standard library only).

Usage (from the repository root):  python3 tool/make_piano.py

Writes:
  assets/sounds/piano/<midi>.wav for MIDI 36..96 every minor third (the same
  grid as the Salamander samples, see tool/prepare_salamander.py). These are
  only the synthesized FALLBACK used when the real piano samples fail to
  load. Mono, 22050 Hz, 16-bit. Length 2.4 s (C2) .. 1.0 s (C7).
  assets/sounds/synth/{organ,pure}_<midi>.wav: seamlessly loopable 0.5 s
  sustains (whole file is the loop; an exact whole number of periods),
  assets/sounds/synth/bell_<midi>.wav: decaying bell, 1.8 s,
  for MIDI 36..96 every 6 semitones (pitch-shifted at runtime).
  assets/sounds/{correct,wrong,star,lesson_complete,tick,tock}.wav

Piano model (additive):
  * partials n=1..N with stretch tuning f_n = n f0 sqrt(1 + B n^2), B rising
    with pitch;
  * each partial decays exponentially, faster for higher partials and higher
    notes; a two-stage decay (prompt + aftersound) per partial;
  * up to three slightly detuned "strings" per partial -> gentle beating;
  * a short filtered noise burst for the hammer;
  * a spectral lowpass (amplitude roll-off) whose cutoff rises with pitch and
    velocity-like brightness.
Fixed seed: output is deterministic.
"""

import math
import os
import random
import struct
import wave

RATE = 22050
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'sounds')
PIANO_DIR = os.path.join(ROOT, 'piano')
random.seed(20261225)


def write_wav(path, samples, peak=0.5):
    m = max(1e-9, max(abs(s) for s in samples))
    g = peak / m
    data = bytearray()
    for s in samples:
        v = int(round(max(-1.0, min(1.0, s * g)) * 32767))
        data += struct.pack('<h', v)
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(bytes(data))


def add_partial(buf, freq, amp, decay_fast, decay_slow, phase=0.0, attack=0.004):
    """Add a decaying sine using a complex-rotation oscillator (fast in pure python)."""
    n = len(buf)
    w = 2 * math.pi * freq / RATE
    cr, ci = math.cos(w), math.sin(w)
    re, im = math.cos(phase), math.sin(phase)
    ef = math.exp(-1.0 / (decay_fast * RATE))
    es = math.exp(-1.0 / (decay_slow * RATE))
    af, as_ = amp * 0.7, amp * 0.3
    att = max(1, int(attack * RATE))
    for i in range(n):
        v = (af + as_) * im
        if i < att:
            v *= i / att
        buf[i] += v
        re, im = re * cr - im * ci, re * ci + im * cr
        af *= ef
        as_ *= es
        if af + as_ < 1e-5:
            break


def piano_note(midi):
    f0 = 440.0 * 2 ** ((midi - 69) / 12.0)
    t = (midi - 36) / 60.0  # 0 low .. 1 high
    dur = 2.4 - 1.4 * t
    n = int(dur * RATE)
    buf = [0.0] * n
    B = 0.00012 * math.exp(4.0 * t)  # inharmonicity rises toward treble
    cutoff = 1200 + 5200 * t  # spectral lowpass
    base_decay = 1.6 - 1.15 * t
    strings = 2 if midi < 48 else 3
    detunes = [0.0, 0.9, -0.7][:strings]  # cents
    for k in range(1, 13):
        fk = k * f0 * math.sqrt(1 + B * k * k)
        if fk > 9500:
            break
        amp = (1.0 / k ** 0.9) / (1 + (fk / cutoff) ** 2.5)
        if k == 1 and midi < 48:
            amp *= 0.7  # bass fundamentals are weaker than 2nd partial
        df = base_decay / (1 + 0.35 * (k - 1)) * 0.35
        ds = base_decay / (1 + 0.25 * (k - 1)) * 2.2
        ns = strings if k <= 4 else 1
        for s in range(ns):
            cents = detunes[s] * (1 + 0.3 * k)
            add_partial(buf, fk * 2 ** (cents / 1200), amp / ns, df, ds,
                        phase=random.random() * 6.28)
    # Hammer: short lowpassed noise burst.
    ham_len = int(0.025 * RATE)
    lp = 0.0
    a = 0.15 + 0.4 * t
    for i in range(ham_len):
        lp += a * (random.uniform(-1, 1) - lp)
        buf[i] += lp * 0.25 * math.exp(-i / (0.006 * RATE))
    # Fade-out tail (last 35%) so the file ends in silence.
    fade = int(n * 0.35)
    for i in range(fade):
        x = i / fade
        buf[n - fade + i] *= 0.5 * (1 + math.cos(math.pi * x))
    # Louder perceived level in the bass is normalised away; keep treble slightly quieter.
    return buf, 0.55 - 0.1 * t


# --- sound effects: soft mallet / bell tones -----------------------------------

def mallet(buf, at, freq, amp, decay, partials=((1, 1.0), (4.0, 0.12), (10.0, 0.03))):
    start = int(at * RATE)
    tmp = [0.0] * (len(buf) - start)
    for ratio, a in partials:
        if freq * ratio < RATE / 2.2:
            add_partial(tmp, freq * ratio, amp * a, decay / ratio ** 0.5, decay * 1.5 / ratio ** 0.5,
                        attack=0.006)
    for i, v in enumerate(tmp):
        buf[start + i] += v


def fade_end(buf, sec=0.08):
    f = int(sec * RATE)
    for i in range(f):
        buf[-f + i] *= 1 - i / f
    return buf


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12.0)


def sfx():
    out = {}
    b = [0.0] * int(0.7 * RATE)
    mallet(b, 0.0, hz(72), 1.0, 0.25)
    mallet(b, 0.09, hz(79), 1.0, 0.3)
    out['correct'] = (fade_end(b), 0.45)
    b = [0.0] * int(0.6 * RATE)
    mallet(b, 0.0, hz(55), 1.0, 0.2, ((1, 1.0), (2.0, 0.2)))
    mallet(b, 0.12, hz(53), 0.9, 0.25, ((1, 1.0), (2.0, 0.2)))
    out['wrong'] = (fade_end(b), 0.38)
    b = [0.0] * int(0.9 * RATE)
    bell = ((1, 1.0), (2.76, 0.25), (5.4, 0.08))
    mallet(b, 0.0, hz(84), 1.0, 0.35, bell)
    mallet(b, 0.06, hz(88), 0.8, 0.35, bell)
    mallet(b, 0.12, hz(91), 0.7, 0.4, bell)
    out['star'] = (fade_end(b), 0.4)
    b = [0.0] * int(1.8 * RATE)
    for i, m in enumerate([60, 64, 67, 72]):
        mallet(b, i * 0.12, hz(m), 1.0, 0.5)
    for m in [60, 64, 67, 72, 76]:
        mallet(b, 0.55, hz(m), 0.5, 0.7)
    out['lesson_complete'] = (fade_end(b, 0.3), 0.45)
    wood = ((1, 1.0), (2.3, 0.3))
    b = [0.0] * int(0.09 * RATE)
    mallet(b, 0.0, 1800, 1.0, 0.012, wood)
    out['tick'] = (fade_end(b, 0.02), 0.5)
    b = [0.0] * int(0.09 * RATE)
    mallet(b, 0.0, 1150, 1.0, 0.014, wood)
    out['tock'] = (fade_end(b, 0.02), 0.42)
    return out


# --- extra instruments ------------------------------------------------------

SYNTH_DIR = os.path.join(ROOT, 'synth')


def loop_tone(midi, partials):
    """0.5 s that loops seamlessly: frequency nudged to whole periods (< 2 cents)."""
    n = int(0.5 * RATE)
    f0 = hz(midi)
    periods = max(1, round(f0 * n / RATE))
    f = periods * RATE / n
    buf = [0.0] * n
    for k, a in partials:
        if f * k >= RATE / 2.2:
            continue
        w = 2 * math.pi * f * k / RATE
        for i in range(n):
            buf[i] += a * math.sin(w * i)
    return buf


def organ(midi):
    # Drawbars 8' 4' 2 2/3' 2' (+ a little 16' in the treble).
    return loop_tone(midi, [(1, 1.0), (2, 0.6), (3, 0.35), (4, 0.3), (6, 0.12), (8, 0.08)]), 0.4


def pure(midi):
    return loop_tone(midi, [(1, 1.0), (2, 0.06), (3, 0.02)]), 0.45


def bell(midi):
    b = [0.0] * int(1.8 * RATE)
    mallet(b, 0.0, hz(midi), 1.0, 0.9 - 0.4 * (midi - 36) / 60,
           ((1, 1.0), (2.0, 0.35), (2.76, 0.3), (5.4, 0.12), (8.93, 0.05)))
    return fade_end(b, 0.4), 0.45


def main():
    os.makedirs(SYNTH_DIR, exist_ok=True)
    for midi in range(36, 97, 6):
        for name, fn in (('organ', organ), ('pure', pure), ('bell', bell)):
            buf, peak = fn(midi)
            write_wav(os.path.join(SYNTH_DIR, '%s_%d.wav' % (name, midi)), buf, peak)
    os.makedirs(PIANO_DIR, exist_ok=True)
    for f in os.listdir(PIANO_DIR):
        if f.endswith('.wav'):
            os.remove(os.path.join(PIANO_DIR, f))
    for midi in range(36, 97, 3):
        buf, peak = piano_note(midi)
        write_wav(os.path.join(PIANO_DIR, '%d.wav' % midi), buf, peak)
    for name, (buf, peak) in sfx().items():
        write_wav(os.path.join(ROOT, name + '.wav'), buf, peak)
    print('done')


if __name__ == '__main__':
    main()
