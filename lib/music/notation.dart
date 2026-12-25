import 'theory.dart';

/// One thing on the staff: a note, a chord or a rest, with a length.
class StaffEvent {
  const StaffEvent({
    required this.pitches,
    required this.base,
    this.dotted = false,
  });

  /// Empty for a rest.
  final List<Pitch> pitches;

  /// `w`, `h`, `q`, `8` or `16`.
  final String base;
  final bool dotted;

  bool get isRest => pitches.isEmpty;

  /// Length in quarter-note beats (q = 1).
  double get beats {
    final b = switch (base) {
      'w' => 4.0,
      'h' => 2.0,
      'q' => 1.0,
      '8' => 0.5,
      '16' => 0.25,
      _ => throw FormatException('Unknown duration $base'),
    };
    return dotted ? b * 1.5 : b;
  }

  /// "C4/q", "C4+E4+G4/h.", "r/8".
  static StaffEvent parse(String code) {
    final slash = code.lastIndexOf('/');
    if (slash < 0) throw FormatException('Missing duration: $code');
    final head = code.substring(0, slash);
    var dur = code.substring(slash + 1);
    final dotted = dur.endsWith('.');
    if (dotted) dur = dur.substring(0, dur.length - 1);
    final pitches = head == 'r'
        ? <Pitch>[]
        : [for (final p in head.split('+')) Pitch.parse(p)];
    final e = StaffEvent(pitches: pitches, base: dur, dotted: dotted);
    e.beats; // validates
    return e;
  }

  @override
  String toString() =>
      '${isRest ? 'r' : pitches.join('+')}/$base${dotted ? '.' : ''}';
}

enum Clef { treble, bass, grand }

/// What to draw on a staff.
class Staff {
  const Staff({
    this.clef = Clef.treble,
    this.keySignature,
    this.time,
    this.events = const [],
  });

  final Clef clef;

  /// Major key name such as "G" or "Eb"; null = no key signature.
  final String? keySignature;

  /// "4/4", "3/4", "6/8"; null = no time signature and no barlines.
  final String? time;
  final List<StaffEvent> events;

  /// Beats (in quarter notes) per bar, from [time].
  double? get beatsPerBar {
    final t = time;
    if (t == null) return null;
    final parts = t.split('/');
    return int.parse(parts[0]) * 4 / int.parse(parts[1]);
  }

  factory Staff.fromJson(Map<String, dynamic> j) => Staff(
        clef: Clef.values.byName((j['clef'] as String?) ?? 'treble'),
        keySignature: j['key'] as String?,
        time: j['time'] as String?,
        events: [
          for (final e in (j['notes'] as List? ?? const [])) StaffEvent.parse(e as String)
        ],
      );
}

/// Sharps or flats in a major key signature: positive = sharps.
int keySignatureCount(String majorKey) {
  const order = ['Cb', 'Gb', 'Db', 'Ab', 'Eb', 'Bb', 'F', 'C', 'G', 'D', 'A', 'E', 'B', 'F#', 'C#'];
  final i = order.indexOf(majorKey);
  if (i < 0) throw FormatException('Unknown key $majorKey');
  return i - 7;
}

/// Letters (0 = C ... 6 = B) sharpened or flattened by a key signature, in
/// the order they are written.
List<int> keySignatureLetters(int count) {
  const sharps = [3, 0, 4, 1, 5, 2, 6]; // F C G D A E B
  const flats = [6, 2, 5, 1, 4, 0, 3]; // B E A D G C F
  return count >= 0 ? sharps.sublist(0, count) : flats.sublist(0, -count);
}
