import '../music/notation.dart';

/// Pure timing logic for rhythm exercises. Times are milliseconds from the
/// first beat after the count-in.

/// Milliseconds per quarter-note beat.
double beatMs(int bpm) => 60000 / bpm;

/// One note the learner should tap.
class ExpectedOnset {
  const ExpectedOnset(this.eventIndex, this.ms);
  final int eventIndex;
  final double ms;
}

/// Onsets of every non-rest event (rests are silent, so leading rests make
/// a pickup: the first tap comes after them). A note tied from the previous
/// event is held, not tapped again.
List<ExpectedOnset> expectedOnsets(List<StaffEvent> events, int bpm) {
  final out = <ExpectedOnset>[];
  final b = beatMs(bpm);
  var t = 0.0;
  for (var i = 0; i < events.length; i++) {
    final e = events[i];
    final held = i > 0 && events[i - 1].tie && !events[i - 1].isRest;
    if (!e.isRest && !held) out.add(ExpectedOnset(i, t));
    t += e.beats * b;
  }
  return out;
}

/// Total length of the rhythm in milliseconds.
double rhythmLengthMs(List<StaffEvent> events, int bpm) =>
    events.fold<double>(0, (s, e) => s + e.beats) * beatMs(bpm);

/// Count-in beats: [countIn] if given, else the beats in one bar of [time]
/// (4 when there is no time signature). 6/8 counts 2 dotted beats as 3 quarters.
int countInBeats(String? time, int? countIn) {
  if (countIn != null) return countIn;
  if (time == null) return 4;
  final parts = time.split('/');
  final top = int.tryParse(parts[0]) ?? 4;
  final bottom = parts.length > 1 ? int.tryParse(parts[1]) ?? 4 : 4;
  if (bottom == 8) return (top * 4 / 8).round().clamp(1, 8);
  return top.clamp(1, 8);
}

enum TapVerdict { hit, early, late, missed }

class RhythmResult {
  const RhythmResult({required this.verdicts, required this.offsets, required this.extraTaps});

  /// One per expected onset, in order.
  final List<TapVerdict> verdicts;

  /// Signed offset (tap - expected) in ms for each onset; null when missed.
  final List<double?> offsets;

  /// Taps not matched to any note.
  final int extraTaps;

  int get hits => verdicts.where((v) => v == TapVerdict.hit).length;

  /// 0..1: hits count fully, early/late half, extra taps cost like misses.
  double get score {
    final n = verdicts.length + extraTaps;
    if (n == 0) return 1;
    var s = 0.0;
    for (final v in verdicts) {
      if (v == TapVerdict.hit) s += 1;
      if (v == TapVerdict.early || v == TapVerdict.late) s += 0.5;
    }
    return s / n;
  }

  /// Every note tapped within the tolerance and no stray taps.
  bool get passed => extraTaps == 0 && verdicts.every((v) => v == TapVerdict.hit);
}

/// Matches [taps] (ms, same clock as [expected]) to notes. Each tap counts for
/// at most one note: the nearest unused tap within `2 * tolerance` wins.
/// Inside [tolerance] it is a hit; further out it is early or late.
RhythmResult judgeTaps(List<ExpectedOnset> expected, List<double> taps, {int tolerance = 140}) {
  final sorted = [...taps]..sort();
  final used = List<bool>.filled(sorted.length, false);
  final window = tolerance * 2.0;
  final verdicts = <TapVerdict>[];
  final offsets = <double?>[];
  for (final e in expected) {
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < sorted.length; i++) {
      if (used[i]) continue;
      final d = (sorted[i] - e.ms).abs();
      if (d <= window && d < bestD) {
        best = i;
        bestD = d;
      }
    }
    if (best < 0) {
      verdicts.add(TapVerdict.missed);
      offsets.add(null);
      continue;
    }
    used[best] = true;
    final off = sorted[best] - e.ms;
    offsets.add(off);
    verdicts.add(off.abs() <= tolerance
        ? TapVerdict.hit
        : off < 0
            ? TapVerdict.early
            : TapVerdict.late);
  }
  return RhythmResult(
    verdicts: verdicts,
    offsets: offsets,
    extraTaps: used.where((u) => !u).length,
  );
}

/// Tempo mode for sequences: judges the times the learner played each step
/// ([played], ms, any clock) against [expected] onsets, aligned on the first
/// note so only the timing between notes counts.
RhythmResult judgeTempo(List<ExpectedOnset> expected, List<double> played, {int tolerance = 200}) {
  if (expected.isEmpty || played.isEmpty) {
    return judgeTaps(expected, played, tolerance: tolerance);
  }
  final shift = played.first - expected.first.ms;
  return judgeTaps(expected, [for (final p in played) p - shift], tolerance: tolerance);
}
