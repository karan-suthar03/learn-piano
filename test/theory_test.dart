import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/music/theory.dart';

Pitch p(String s) => Pitch.parse(s);
List<String> names(List<Pitch> ps) => [for (final x in ps) x.toString()];

void main() {
  group('Pitch.parse', () {
    test('naturals and middle C', () {
      expect(p('C4').midi, 60);
      expect(p('A4').midi, 69);
      expect(p('B3').midi, 59);
      expect(p('C2').midi, 36);
      expect(p('C7').midi, 96);
    });
    test('accidentals', () {
      expect(p('F#3').midi, 54);
      expect(p('Bb4').midi, 70);
      expect(p('Ex5').midi, p('F#5').midi);
      expect(p('E##5').midi, 78);
      expect(p('Abb3').midi, 55);
      expect(p('Cb4').midi, 59);
      expect(p('B#3').midi, 60);
    });
    test('round trip and equality', () {
      for (final s in ['C4', 'F#3', 'Bb4', 'Ex5', 'Abb3']) {
        expect(p(s), p(s));
      }
      expect(p('F#4').toString(), 'F#4');
      expect(p('Ex5').toString(), 'Ex5');
      expect(p('Bb4') == p('A#4'), isFalse);
    });
    test('rejects junk', () {
      for (final s in ['', 'H4', 'C', '4', 'C#', 'Cbbb4']) {
        expect(() => Pitch.parse(s), throwsFormatException, reason: s);
      }
    });
    test('fromMidi', () {
      expect(Pitch.fromMidi(60).toString(), 'C4');
      expect(Pitch.fromMidi(61).toString(), 'C#4');
      expect(Pitch.fromMidi(61, flats: true).toString(), 'Db4');
      expect(Pitch.fromMidi(59).toString(), 'B3');
      for (var m = 36; m <= 96; m++) {
        expect(Pitch.fromMidi(m).midi, m);
        expect(Pitch.fromMidi(m, flats: true).midi, m);
      }
    });
    test('steps and black keys', () {
      expect(p('D4').step - p('C4').step, 1);
      expect(p('C5').step - p('B4').step, 1);
      expect(isBlack(61), isTrue);
      expect(isBlack(60), isFalse);
      expect(isBlack(p('Bb4').midi), isTrue);
      expect(frequency(69), closeTo(440, 1e-9));
      expect(frequency(81), closeTo(880, 1e-9));
    });
  });

  group('transpose', () {
    Pitch up(String s, String iv) => transpose(p(s), Interval.byShort(iv));
    test('spells by letter', () {
      expect(up('Eb4', 'M3').toString(), 'G4');
      expect(up('F#4', 'm3').toString(), 'A4');
      expect(up('C4', 'M3').toString(), 'E4');
      expect(up('E4', 'M3').toString(), 'G#4');
      expect(up('D4', 'm3').toString(), 'F4');
      expect(up('B3', 'm2').toString(), 'C4');
      expect(up('G4', 'P5').toString(), 'D5');
      expect(up('Bb3', 'P4').toString(), 'Eb4');
      expect(up('A4', 'P8').toString(), 'A5');
      expect(up('F4', 'TT').toString(), 'B4');
    });
    test('semitones always match the interval', () {
      for (final iv in Interval.all) {
        for (final s in ['C4', 'F#3', 'Bb4', 'E4', 'Ab2']) {
          expect(transpose(p(s), iv).midi - p(s).midi, iv.semis, reason: '$s ${iv.short}');
        }
      }
    });
    test('unknown interval', () {
      expect(() => Interval.byShort('X9'), throwsFormatException);
    });
  });

  group('scales', () {
    test('D major has F# and C#', () {
      final s = names(scale(p('D4'), 'major'));
      expect(s, ['D4', 'E4', 'F#4', 'G4', 'A4', 'B4', 'C#5']);
    });
    test('F major has Bb', () {
      expect(names(scale(p('F4'), 'major')), ['F4', 'G4', 'A4', 'Bb4', 'C5', 'D5', 'E5']);
    });
    test('A natural and harmonic minor', () {
      expect(names(scale(p('A3'), 'natural-minor')), ['A3', 'B3', 'C4', 'D4', 'E4', 'F4', 'G4']);
      expect(scale(p('A3'), 'harmonic-minor').last.toString(), 'G#4');
    });
    test('every major scale uses each letter once', () {
      for (final r in ['C4', 'G4', 'Db4', 'F#4', 'Cb4', 'C#4']) {
        final s = scale(p(r), 'major');
        expect({for (final x in s) x.letter}.length, 7, reason: r);
      }
    });
  });

  group('chords', () {
    test('triads', () {
      expect(names(chord(p('C4'), 'major')), ['C4', 'E4', 'G4']);
      expect(names(chord(p('A3'), 'minor')), ['A3', 'C4', 'E4']);
      expect(names(chord(p('B3'), 'diminished')), ['B3', 'D4', 'F4']);
      expect(names(chord(p('C4'), 'augmented')).length, 3);
      expect(chord(p('C4'), 'augmented').last.midi, p('G#4').midi);
    });
    test('sevenths', () {
      expect(names(chord(p('G3'), 'dominant-7')), ['G3', 'B3', 'D4', 'F4']);
      expect(names(chord(p('C4'), 'major-7')), ['C4', 'E4', 'G4', 'B4']);
      expect(names(chord(p('B3'), 'half-diminished-7')), ['B3', 'D4', 'F4', 'A4']);
    });
    test('dim7 is stacked minor thirds with a diminished 7th', () {
      expect(names(chord(p('B3'), 'diminished-7')), ['B3', 'D4', 'F4', 'Ab4']);
      expect(names(chord(p('C#4'), 'diminished-7')), ['C#4', 'E4', 'G4', 'Bb4']);
    });
    test('every chord formula builds', () {
      for (final k in chordFormulas.keys) {
        expect(chord(p('C4'), k).length, chordFormulas[k]!.length);
      }
    });
  });
}
