import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/lessons/rhythm_judge.dart';
import 'package:learn_piano/music/notation.dart';
import 'package:learn_piano/music/theory.dart';

void main() {
  group('StaffEvent.parse', () {
    test('single note', () {
      final e = StaffEvent.parse('C4/q');
      expect(e.pitches.single.midi, 60);
      expect(e.beats, 1);
      expect(e.isRest, isFalse);
    });
    test('chord', () {
      final e = StaffEvent.parse('C4+E4+G4/h');
      expect([for (final p in e.pitches) p.midi], [60, 64, 67]);
      expect(e.beats, 2);
    });
    test('rest and dotted', () {
      final r = StaffEvent.parse('r/8');
      expect(r.isRest, isTrue);
      expect(r.beats, 0.5);
      expect(StaffEvent.parse('C4/h.').beats, 3);
      expect(StaffEvent.parse('D4/q.').beats, 1.5);
      expect(StaffEvent.parse('E4/w').beats, 4);
      expect(StaffEvent.parse('E4/16').beats, 0.25);
    });
    test('round trip', () {
      for (final s in ['C4/q', 'C4+E4+G4/h.', 'r/8', 'F#3/16', 'Bb4/w']) {
        expect(StaffEvent.parse(s).toString(), s);
      }
    });
    test('rejects junk', () {
      for (final s in ['C4', 'C4/x', 'H4/q', 'C4/', 'C4+/q']) {
        expect(() => StaffEvent.parse(s), throwsFormatException, reason: s);
      }
    });
  });

  group('Staff', () {
    test('fromJson', () {
      final s = Staff.fromJson({
        'clef': 'bass',
        'key': 'F',
        'time': '3/4',
        'notes': ['C3/q', 'r/q', 'E3/q'],
      });
      expect(s.clef, Clef.bass);
      expect(s.keySignature, 'F');
      expect(s.events.length, 3);
      expect(s.beatsPerBar, 3);
    });
    test('beats per bar', () {
      expect(const Staff(time: '4/4').beatsPerBar, 4);
      expect(const Staff(time: '6/8').beatsPerBar, 3);
      expect(const Staff(time: '2/2').beatsPerBar, 4);
      expect(const Staff().beatsPerBar, isNull);
    });
  });

  group('key signatures', () {
    test('counts', () {
      expect(keySignatureCount('C'), 0);
      expect(keySignatureCount('G'), 1);
      expect(keySignatureCount('D'), 2);
      expect(keySignatureCount('E'), 4);
      expect(keySignatureCount('C#'), 7);
      expect(keySignatureCount('F'), -1);
      expect(keySignatureCount('Eb'), -3);
      expect(keySignatureCount('Cb'), -7);
      expect(() => keySignatureCount('H'), throwsFormatException);
    });
    test('letters in written order', () {
      expect(keySignatureLetters(0), isEmpty);
      expect(keySignatureLetters(1), [3]); // F#
      expect(keySignatureLetters(2), [3, 0]); // F# C#
      expect(keySignatureLetters(-1), [6]); // Bb
      expect(keySignatureLetters(-3), [6, 2, 5]); // Bb Eb Ab
      expect(keySignatureLetters(7).length, 7);
    });
  });
  group('extended syntax', () {
    test('dynamics', () {
      expect(StaffEvent.parse('C4/q:f').velocity, 0.8);
      expect(StaffEvent.parse('C4/q:pp').velocity, 0.2);
      expect(StaffEvent.parse('C4/q:mf').dynamic, 'mf');
      expect(StaffEvent.parse('C4/q').velocity, defaultVelocity);
      final carried = withDynamics(
          [for (final c in ['C4/q:p', 'D4/q', 'E4/q:ff', 'F4/q']) StaffEvent.parse(c)]);
      expect([for (final e in carried) e.velocity], [0.35, 0.35, 1.0, 1.0]);
    });
    test('triplets', () {
      expect(StaffEvent.parse('C4/8t').beats, closeTo(1 / 3, 1e-9));
      expect(StaffEvent.parse('C4/qt').beats, closeTo(2 / 3, 1e-9));
      expect(StaffEvent.parse('C4/8t').base, '8');
    });
    test('ties and articulations', () {
      expect(StaffEvent.parse('C4/h~').tie, isTrue);
      expect(StaffEvent.parse('~C4/h').tie, isTrue);
      final s = StaffEvent.parse('C4/q.s');
      expect(s.staccato, isTrue);
      expect(s.dotted, isFalse);
      expect(s.gate, lessThan(1));
      final d = StaffEvent.parse('C4/q..s>');
      expect(d.dotted && d.staccato && d.accent, isTrue);
      expect(StaffEvent.parse('C4/q>:p').velocity, closeTo(0.5, 1e-9));
    });
    test('round trip and junk', () {
      for (final c in ['C4/8t', 'C4/h~', 'C4/q.s', 'C4/q>', 'C4/q.:mf', 'C4/qt.s>~:ff']) {
        expect(StaffEvent.parse(c).toString(), c);
      }
      for (final c in ['C4/q:fff', 'C4/qx', 'r/q~', 'r/q.s', 'C4/q:']) {
        expect(() => StaffEvent.parse(c), throwsFormatException, reason: c);
      }
    });
    test('playList merges ties and sets instrument', () {
      final pl = playList([for (final c in ['C4/h~', 'C4/q', 'r/q', 'D4/q:f']) StaffEvent.parse(c)],
          instrument: 'bell');
      expect(pl.events.length, 3);
      expect(pl.events.first.beats, 3);
      expect(pl.index, [0, 2, 3]);
      expect(pl.events.every((e) => e.instrument == 'bell'), isTrue);
      expect(pl.events.last.velocity, 0.8);
    });
  });

  group('rhythm with new syntax', () {
    List<StaffEvent> ev(List<String> c) => [for (final x in c) StaffEvent.parse(x)];
    test('leading rest is a pickup', () {
      final on = expectedOnsets(ev(['r/q', 'r/q', 'r/q', 'B4/q']), 60);
      expect(on.single.ms, 3000);
      expect(on.single.eventIndex, 3);
      expect(judgeTaps(on, [3010]).passed, isTrue);
      expect(judgeTaps(on, [0]).passed, isFalse);
    });
    test('ties are held, triplets are timed', () {
      final on = expectedOnsets(ev(['B4/h~', 'B4/q', 'B4/8t', 'B4/8t', 'B4/8t']), 60);
      expect([for (final o in on) o.ms.round()], [0, 3000, 3333, 3667]);
    });
    test('tempo mode aligns on the first note', () {
      final on = expectedOnsets(ev(['C4/q', 'D4/q', 'E4/h']), 60);
      expect(judgeTempo(on, [5000, 6000, 7050]).passed, isTrue);
      expect(judgeTempo(on, [5000, 5400, 7050]).passed, isFalse);
    });
  });

  group('degree helpers', () {
    test('cadence I-IV-V-I', () {
      final c = cadence('G');
      expect(c.length, 5);
      expect([for (final p in c[0].pitches) p.toString()], ['G3', 'B3', 'D4']);
      expect([for (final p in c[1].pitches) p.toString()], ['C4', 'E4', 'G4']);
      expect(c.last.isRest, isTrue);
    });
    test('scaleDegree', () {
      expect(scaleDegree(Pitch.parse('E4'), 'C'), 3);
      expect(scaleDegree(Pitch.parse('F#5'), 'D'), 3);
      expect(scaleDegree(Pitch.parse('F4'), 'G'), isNull);
    });
  });
}
