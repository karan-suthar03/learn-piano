import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/lessons/drills.dart';
import 'package:learn_piano/music/notation.dart';

void main() {
  test('same seed gives the same items', () {
    final a = generateDrill(drill: 'name-note', pool: ['C4', 'D4', 'E4', 'F4', 'G4'], seed: 7);
    final b = generateDrill(drill: 'name-note', pool: ['C4', 'D4', 'E4', 'F4', 'G4'], seed: 7);
    expect([for (final i in a) i.options.join()], [for (final i in b) i.options.join()]);
  });

  test('name-note items are well formed', () {
    final items = generateDrill(
        drill: 'name-note', pool: ['C4', 'E4'], count: 12, clef: Clef.bass, seed: 1);
    expect(items, hasLength(12));
    for (var n = 0; n < items.length; n++) {
      final it = items[n];
      expect(it.options.length, 4);
      expect(it.options.toSet().length, 4);
      expect(it.staff!.clef, Clef.bass);
      final p = it.staff!.events.single.pitches.single;
      expect(it.options[it.answerIndex], p.display);
      if (n > 0) {
        expect(p, isNot(items[n - 1].staff!.events.single.pitches.single));
      }
    }
  });

  test('find-key items have targets', () {
    final items = generateDrill(drill: 'find-key', pool: ['F#4', 'C4'], count: 5, seed: 3);
    for (final it in items) {
      expect(it.isChoice, isFalse);
      expect(['F♯', 'C'], contains(it.target!.display));
    }
  });

  test('interval-ear plays root and top', () {
    final items = generateDrill(drill: 'interval-ear', pool: ['M3', 'P5', 'octave'], seed: 2);
    for (final it in items) {
      expect(it.options.length, 3);
      final name = it.options[it.answerIndex];
      final semis = it.play[1].pitches.single.midi - it.play[0].pitches.single.midi;
      expect(semis, {'major 3rd': 4, 'perfect 5th': 7, 'octave': 12}[name]);
    }
  });

  test('chord-ear builds the chord', () {
    final items = generateDrill(drill: 'chord-ear', pool: ['major', 'minor'], count: 6, seed: 4);
    for (final it in items) {
      final ps = it.play.single.pitches;
      final third = ps[1].midi - ps[0].midi;
      expect(it.options[it.answerIndex], third == 4 ? 'major' : 'minor');
    }
  });

  test('unknown drill throws', () {
    expect(() => generateDrill(drill: 'nope', pool: ['C4']), throwsFormatException);
  });
}
