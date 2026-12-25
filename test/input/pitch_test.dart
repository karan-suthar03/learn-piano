import 'dart:math' as math;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/input/pitch.dart';

const rate = 44100.0;

List<double> sine(double hz, double seconds, {double amp = 0.5}) => [
      for (var i = 0; i < (rate * seconds).round(); i++) amp * math.sin(2 * math.pi * hz * i / rate)
    ];

/// Piano-like: inharmonic-ish partials, strong 2nd harmonic, weak
/// fundamental, exponential decay and a sharp attack.
List<double> piano(double hz, double seconds, {double amp = 0.5, int seed = 1}) {
  final rnd = math.Random(seed);
  final n = (rate * seconds).round();
  const partials = [0.6, 1.0, 0.5, 0.35, 0.2, 0.12];
  const b = 0.0004; // inharmonicity
  final phases = [for (var _ in partials) rnd.nextDouble() * 2 * math.pi];
  return [
    for (var i = 0; i < n; i++)
      () {
        final t = i / rate;
        final env = math.min(1.0, t / 0.004) * math.exp(-t * 2.5);
        var s = 0.0;
        for (var k = 0; k < partials.length; k++) {
          final h = k + 1;
          final f = hz * h * math.sqrt(1 + b * h * h);
          if (f > rate / 2) continue;
          s += partials[k] * math.sin(2 * math.pi * f * t + phases[k]) * math.exp(-t * h * 0.6);
        }
        return amp * env * s / 2.2 + (rnd.nextDouble() - 0.5) * 0.002;
      }()
  ];
}

List<double> noise(double seconds, {double amp = 0.3, int seed = 7}) {
  final rnd = math.Random(seed);
  return [for (var i = 0; i < (rate * seconds).round(); i++) (rnd.nextDouble() * 2 - 1) * amp];
}

List<double> silence(double seconds) => List.filled((rate * seconds).round(), 0.0);

List<int> onsOf(List<NoteChange> cs) => [for (final c in cs) if (c.kind == NoteChangeKind.on) c.midi];

void main() {
  group('Yin', () {
    final yin = Yin(sampleRate: rate / 2);
    for (final midi in [36, 45, 57, 60, 69, 76, 84, 96]) {
      test('sine at midi $midi', () {
        final hz = midiToHz(midi);
        final s = sine(hz, 0.2);
        final dec = [for (var i = 0; i + 1 < s.length; i += 2) (s[i] + s[i + 1]) / 2];
        final e = yin.detect(dec.sublist(1000, 1000 + yin.frameSize));
        expect(e.clarity, greaterThan(0.9));
        expect(1200 * math.log(e.hz / hz) / math.ln2, closeTo(0, 5));
      });
    }

    test('white noise is not clear', () {
      final s = noise(0.2);
      final e = yin.detect(s.sublist(0, yin.frameSize));
      expect(e.clarity, lessThan(0.8));
    });
  });

  group('PitchPipeline', () {
    for (final midi in [36, 43, 48, 55, 60, 64, 69, 72, 79, 84, 91, 96]) {
      test('piano-like note $midi gives exactly one note-on', () {
        final pipe = PitchPipeline(inputRate: rate);
        final out = [
          ...pipe.addSamples(silence(0.1)),
          ...pipe.addSamples(piano(midiToHz(midi), 0.6)),
          ...pipe.addSamples(silence(0.3)),
        ];
        expect(onsOf(out), [midi]);
        expect(out.last.kind, NoteChangeKind.off);
      });
    }

    test('a melody of piano notes', () {
      final pipe = PitchPipeline(inputRate: rate);
      final melody = [60, 62, 64, 65, 67, 67, 60];
      final out = <NoteChange>[];
      for (var i = 0; i < melody.length; i++) {
        out.addAll(pipe.addSamples(piano(midiToHz(melody[i]), 0.35, seed: i)));
        out.addAll(pipe.addSamples(silence(0.08)));
      }
      expect(onsOf(out), melody);
    });

    test('legato sines change note without a gap', () {
      final pipe = PitchPipeline(inputRate: rate);
      final out = [
        ...pipe.addSamples(sine(midiToHz(57), 0.3)),
        ...pipe.addSamples(sine(midiToHz(59), 0.3)),
      ];
      expect(onsOf(out), [57, 59]);
    });

    test('noise and silence produce nothing', () {
      final pipe = PitchPipeline(inputRate: rate);
      final out = [
        ...pipe.addSamples(silence(0.2)),
        ...pipe.addSamples(noise(1.0)),
        ...pipe.addSamples(noise(0.5, amp: 0.02, seed: 3)),
      ];
      expect(onsOf(out), isEmpty);
    });

    test('a note in light noise is still found', () {
      final pipe = PitchPipeline(inputRate: rate);
      final p = piano(midiToHz(67), 0.5);
      final n = noise(0.5, amp: 0.01);
      final out = pipe.addSamples([for (var i = 0; i < p.length; i++) p[i] + n[i]]);
      expect(onsOf(out), [67]);
    });

    test('out of range (below C2) is ignored', () {
      final pipe = PitchPipeline(inputRate: rate);
      final out = pipe.addSamples(sine(midiToHz(28), 0.5));
      expect(onsOf(out).where((m) => m < kMicLowMidi), isEmpty);
    });

    test('PCM16 bytes, odd chunk sizes', () {
      final pipe = PitchPipeline(inputRate: rate);
      final s = [...silence(0.05), ...sine(midiToHz(64), 0.4, amp: 0.4), ...silence(0.2)];
      final bytes = <int>[];
      for (final v in s) {
        final i = (v * 32767).round() & 0xFFFF;
        bytes..add(i & 0xFF)..add(i >> 8);
      }
      final out = <NoteChange>[];
      for (var i = 0; i < bytes.length; i += 333) {
        out.addAll(pipe.addPcm16(Uint8List.fromList(bytes.sublist(i, math.min(bytes.length, i + 333)))));
      }
      expect(onsOf(out), [64]);
    });
  });

  test('centsOff', () {
    expect(centsOff(440), closeTo(0, 0.01));
    expect(centsOff(440 * math.pow(2, 20 / 1200).toDouble()), closeTo(20, 0.01));
  });
}
