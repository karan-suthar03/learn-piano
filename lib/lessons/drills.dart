import 'dart:math';

import '../music/notation.dart';
import '../music/theory.dart';

/// Kinds of drill item.
enum DrillKind { nameNote, findKey, intervalEar, chordEar }

DrillKind? drillKindOf(String? name) => switch (name) {
      'name-note' => DrillKind.nameNote,
      'find-key' => DrillKind.findKey,
      'interval-ear' => DrillKind.intervalEar,
      'chord-ear' => DrillKind.chordEar,
      _ => null,
    };

/// One generated drill question.
class DrillItem {
  const DrillItem({
    required this.kind,
    required this.prompt,
    this.staff,
    this.play = const [],
    this.options = const [],
    this.answerIndex = 0,
    this.target,
  });

  final DrillKind kind;
  final String prompt;

  /// name-note: the note to read.
  final Staff? staff;

  /// Ear drills: what to hear.
  final List<StaffEvent> play;

  /// Choice drills (name-note, ear drills).
  final List<String> options;
  final int answerIndex;

  /// find-key: the key to tap (any octave).
  final Pitch? target;

  bool get isChoice => kind != DrillKind.findKey;
}

/// Human label for an interval given by short ("M3") or long name.
Interval intervalFor(String s) {
  for (final i in Interval.all) {
    if (i.short == s || i.name == s) return i;
  }
  throw FormatException('Unknown interval $s');
}

String chordLabel(String kind) => kind.replaceAll('-', ' ');

const _earRoots = ['C4', 'D4', 'E4', 'F4', 'G4', 'A3', 'Bb3', 'Eb4'];

/// Generates [count] items for drill [drill] from [pool]. Deterministic for a
/// given [seed]. The same answer never comes twice in a row when the pool
/// allows it.
List<DrillItem> generateDrill({
  required String drill,
  required List<String> pool,
  int count = 10,
  Clef clef = Clef.treble,
  int seed = 0,
}) {
  final kind = drillKindOf(drill);
  if (kind == null) throw FormatException('Unknown drill $drill');
  if (pool.isEmpty) throw const FormatException('Empty drill pool');
  final rnd = Random(seed);
  final items = <DrillItem>[];
  String? last;
  for (var n = 0; n < count; n++) {
    var pick = pool[rnd.nextInt(pool.length)];
    if (pool.toSet().length > 1) {
      while (pick == last) {
        pick = pool[rnd.nextInt(pool.length)];
      }
    }
    last = pick;
    items.add(switch (kind) {
      DrillKind.nameNote => _nameNote(pick, pool, clef, rnd),
      DrillKind.findKey => _findKey(pick),
      DrillKind.intervalEar => _intervalEar(pick, pool, rnd),
      DrillKind.chordEar => _chordEar(pick, pool, rnd),
    });
  }
  return items;
}

List<String> _options(String right, Iterable<String> candidates, Random rnd, {int max = 4}) {
  final others = candidates.where((c) => c != right).toSet().toList()..shuffle(rnd);
  final opts = [right, ...others.take(max - 1)]..shuffle(rnd);
  return opts;
}

DrillItem _nameNote(String pick, List<String> pool, Clef clef, Random rnd) {
  final p = Pitch.parse(pick);
  final right = p.display;
  final cands = <String>{
    for (final s in pool) Pitch.parse(s).display,
  };
  // Pad with neighbouring letters so there are always 4 choices.
  for (var d = 1; cands.length < 4 && d < 7; d++) {
    cands.add(letters[(p.letter + d) % 7]);
    if (cands.length < 4) cands.add(letters[(p.letter - d + 7) % 7]);
  }
  final opts = _options(right, cands, rnd);
  return DrillItem(
    kind: DrillKind.nameNote,
    prompt: 'Which note is this?',
    staff: Staff(clef: clef, events: [StaffEvent(pitches: [p], base: 'w')]),
    options: opts,
    answerIndex: opts.indexOf(right),
  );
}

DrillItem _findKey(String pick) {
  final p = Pitch.parse(pick);
  return DrillItem(kind: DrillKind.findKey, prompt: 'Find ${p.display}', target: p);
}

DrillItem _intervalEar(String pick, List<String> pool, Random rnd) {
  final iv = intervalFor(pick);
  final root = Pitch.parse(_earRoots[rnd.nextInt(_earRoots.length)]);
  final top = transpose(root, iv);
  final right = iv.name;
  final opts = _options(right, {for (final s in pool) intervalFor(s).name}, rnd,
      max: pool.toSet().length.clamp(2, 6));
  return DrillItem(
    kind: DrillKind.intervalEar,
    prompt: 'Which interval?',
    play: [
      StaffEvent(pitches: [root], base: 'q'),
      StaffEvent(pitches: [top], base: 'q'),
      StaffEvent(pitches: [root, top], base: 'h'),
    ],
    options: opts,
    answerIndex: opts.indexOf(right),
  );
}

DrillItem _chordEar(String pick, List<String> pool, Random rnd) {
  if (!chordFormulas.containsKey(pick)) throw FormatException('Unknown chord $pick');
  final root = Pitch.parse(_earRoots[rnd.nextInt(_earRoots.length)]);
  final notes = chord(root, pick);
  final right = chordLabel(pick);
  final opts = _options(right, {for (final s in pool) chordLabel(s)}, rnd,
      max: pool.toSet().length.clamp(2, 6));
  return DrillItem(
    kind: DrillKind.chordEar,
    prompt: 'Which chord?',
    play: [StaffEvent(pitches: notes, base: 'h')],
    options: opts,
    answerIndex: opts.indexOf(right),
  );
}
