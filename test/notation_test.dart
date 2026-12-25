import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/music/notation.dart';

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
}
