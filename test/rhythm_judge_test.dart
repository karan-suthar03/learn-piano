import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/lessons/rhythm_judge.dart';
import 'package:learn_piano/music/notation.dart';

List<StaffEvent> ev(List<String> s) => [for (final x in s) StaffEvent.parse(x)];

void main() {
  test('onsets skip rests and follow durations', () {
    final on = expectedOnsets(ev(['B4/q', 'r/q', 'B4/8', 'B4/8', 'B4/h']), 60);
    expect(on.map((o) => o.ms), [0, 2000, 2500, 3000]);
    expect(on.map((o) => o.eventIndex), [0, 2, 3, 4]);
    expect(expectedOnsets(ev(['B4/q.', 'B4/8']), 120).last.ms, 750);
    expect(rhythmLengthMs(ev(['B4/q', 'B4/h']), 60), 3000);
  });

  test('count-in from time signature', () {
    expect(countInBeats('3/4', null), 3);
    expect(countInBeats('6/8', null), 3);
    expect(countInBeats(null, null), 4);
    expect(countInBeats('4/4', 2), 2);
  });

  test('judging hits, early, late, missed and extra taps', () {
    final on = expectedOnsets(ev(['B4/q', 'B4/q', 'B4/q', 'B4/q']), 60);
    final r = judgeTaps(on, [30, 800, 2200, 5000], tolerance: 140);
    expect(r.verdicts, [TapVerdict.hit, TapVerdict.early, TapVerdict.late, TapVerdict.missed]);
    expect(r.extraTaps, 1);
    expect(r.passed, isFalse);
    expect(r.offsets.first, 30);
  });

  test('perfect taps pass with score 1', () {
    final on = expectedOnsets(ev(['B4/q', 'B4/q', 'B4/h']), 72);
    final r = judgeTaps(on, [for (final o in on) o.ms + 20]);
    expect(r.passed, isTrue);
    expect(r.score, 1);
  });

  test('one tap cannot count for two notes', () {
    final on = expectedOnsets(ev(['B4/16', 'B4/16']), 60); // 250 ms apart
    final r = judgeTaps(on, [120]);
    expect(r.verdicts.where((v) => v == TapVerdict.missed).length, 1);
    expect(r.passed, isFalse);
  });
}
