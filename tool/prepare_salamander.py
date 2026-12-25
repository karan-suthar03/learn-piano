#!/usr/bin/env python3
"""Convert Salamander Grand Piano V3 samples into Learn Piano's piano assets.

Source:  Salamander Grand Piano V3 by Alexander Holm
         https://freepats.zenvoid.org/Piano/acoustic-grand-piano.html
         (SalamanderGrandPiano-SFZ+FLAC-V3+20200602.tar.gz)
License: Creative Commons Attribution 3.0 (CC-BY 3.0)
         http://creativecommons.org/licenses/by/3.0/
         Credit: "Piano: Salamander Grand Piano by Alexander Holm, CC-BY 3.0"

Usage (download + unpack the archive in an empty temp dir first; nothing
from it is executed, only the FLAC files are read by ffmpeg):

    python3 -I tool/prepare_salamander.py /tmp/x/SalamanderGrandPiano-SFZ+FLAC-V3+20200602/samples

Writes assets/sounds/piano/<midi>_{soft,loud,mellow}.ogg for the sampled
notes C2..C7 every minor third (C, D#, F#, A = the Salamander sample grid):
  soft   = velocity layer v6,  loud = v12 (of 16),
  mellow = v6 low-passed (the 'soft' instrument).
Mono, 32 kHz, Vorbis q4. Trimmed to 2.5 s (bass) .. 1.4 s (C7), leading
silence removed, cosine-ish fade over the last 40 %, loudness normalised
per note (mean volume of the first second) to a per-layer target.
Requires ffmpeg with libvorbis.
"""

import os
import re
import subprocess
import sys

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'sounds', 'piano')
NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
LAYERS = {'soft': (6, -23.0, None), 'loud': (12, -17.0, None), 'mellow': (6, -23.0, 1800)}


def name(midi):
    return '%s%d' % (NAMES[midi % 12], midi // 12 - 1)


def mean_volume(path, dur):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-nostdin', '-i', path, '-t', '1',
                        '-af', 'silenceremove=start_periods=1:start_threshold=-55dB,volumedetect',
                        '-f', 'null', '-'], capture_output=True, text=True, check=True)
    return float(re.search(r'mean_volume: (-?[\d.]+) dB', r.stderr).group(1))


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src_dir = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)
    total = 0
    for midi in range(36, 97, 3):
        t = (midi - 36) / 60.0
        dur = 2.5 - 1.1 * t
        fade = dur * 0.4
        for layer, (vel, target, lowpass) in LAYERS.items():
            src = os.path.join(src_dir, '%sv%d.flac' % (name(midi), vel))
            gain = target - mean_volume(src, dur)
            af = ['silenceremove=start_periods=1:start_threshold=-55dB',
                  'atrim=0:%.3f' % dur,
                  'afade=t=out:st=%.3f:d=%.3f:curve=qsin' % (dur - fade, fade),
                  'volume=%.2fdB' % gain]
            if lowpass:
                af.insert(0, 'lowpass=f=%d,lowpass=f=%d' % ((lowpass + 3200 * t,) * 2))
            af.append('alimiter=limit=0.97:level=false')
            dst = os.path.join(OUT, '%d_%s.ogg' % (midi, layer))
            subprocess.run(['ffmpeg', '-hide_banner', '-nostdin', '-loglevel', 'error', '-y',
                            '-i', src, '-af', ','.join(af), '-ac', '1', '-ar', '32000',
                            '-c:a', 'libvorbis', '-q:a', '4', dst], check=True)
            total += os.path.getsize(dst)
    print('wrote %.2f MB' % (total / 1e6))


if __name__ == '__main__':
    main()
