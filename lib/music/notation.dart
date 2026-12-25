import 'theory.dart';

/// Dynamic marks and the velocity (0-1) each one plays at.
const dynamicVelocity = {
  'pp': 0.2,
  'p': 0.35,
  'mp': 0.5,
  'mf': 0.65,
  'f': 0.8,
  'ff': 1.0,
};

/// Velocity of an event with no dynamic mark.
const defaultVelocity = 0.8;

/// Timbres for listening demos (see `instrument` in docs/CONTENT_FORMAT.md).
const instruments = {'piano', 'soft', 'organ', 'bell', 'pure'};

/// One thing on the staff: a note, a chord or a rest, with a length.
///
/// Code syntax: `[~]pitches/duration[t][.][modifiers][:dynamic]` where
/// modifiers are any of `.s` (staccato), `>` (accent), `~` (tied to the next
/// event), e.g. `C4/q`, `C4/8t`, `C4/h~`, `C4/q.s>`, `C4/q:f`.
class StaffEvent {
  const StaffEvent({
    required this.pitches,
    required this.base,
    this.dotted = false,
    this.triplet = false,
    this.tie = false,
    this.staccato = false,
    this.accent = false,
    this.dynamic,
    this.velocityOverride,
    this.instrument = 'piano',
  });

  /// Empty for a rest.
  final List<Pitch> pitches;

  /// `w`, `h`, `q`, `8` or `16`.
  final String base;
  final bool dotted;

  /// Part of a triplet: lasts 2/3 of [base].
  final bool triplet;

  /// Tied to the next event (which should have the same pitches): the two
  /// sound as one held note and the second is not played or tapped again.
  final bool tie;
  final bool staccato;
  final bool accent;

  /// `pp`, `p`, `mp`, `mf`, `f`, `ff` or null (unmarked).
  final String? dynamic;
  /// Explicit velocity (set by [withDynamics]); null = from [dynamic].
  final double? velocityOverride;

  /// Timbre for playback ([instruments]); copied from the exercise.
  final String instrument;

  /// Loudness 0-1: explicit, else from the most recent dynamic (see
  /// [withDynamics]), else [defaultVelocity]. Accents add 0.15.
  double get velocity {
    final v = velocityOverride ?? dynamicVelocity[dynamic] ?? defaultVelocity;
    return accent ? (v + 0.15).clamp(0.0, 1.0) : v;
  }

  /// Fraction of the event's length the sound lasts (staccato is short).
  double get gate => staccato ? 0.45 : 1.0;

  bool get isRest => pitches.isEmpty;

  /// Length in quarter-note beats (q = 1).
  double get beats {
    var b = switch (base) {
      'w' => 4.0,
      'h' => 2.0,
      'q' => 1.0,
      '8' => 0.5,
      '16' => 0.25,
      _ => throw FormatException('Unknown duration $base'),
    };
    if (dotted) b *= 1.5;
    if (triplet) b *= 2 / 3;
    return b;
  }

  static final _durRe = RegExp(
      r'^(w|h|q|8|16)(t?)(\.(?!s))?((?:\.s|>|~)*)(?::(pp|p|mp|mf|ff|f))?$');

  /// "C4/q", "C4+E4+G4/h.", "r/8", "C4/8t", "C4/h~", "C4/q.s", "C4/q>:f".
  static StaffEvent parse(String code) {
    var src = code;
    var tie = false;
    if (src.startsWith('~')) {
      tie = true;
      src = src.substring(1);
    }
    final slash = src.lastIndexOf('/');
    if (slash < 0) throw FormatException('Missing duration: $code');
    final head = src.substring(0, slash);
    final m = _durRe.firstMatch(src.substring(slash + 1));
    if (m == null) throw FormatException('Bad duration: $code');
    final mods = m.group(4)!;
    final pitches = head == 'r'
        ? <Pitch>[]
        : [for (final p in head.split('+')) Pitch.parse(p)];
    final e = StaffEvent(
      pitches: pitches,
      base: m.group(1)!,
      triplet: m.group(2)!.isNotEmpty,
      dotted: m.group(3) != null,
      tie: tie || mods.contains('~'),
      staccato: mods.contains('.s'),
      accent: mods.contains('>'),
      dynamic: m.group(5),
    );
    if (e.isRest && (e.tie || e.staccato || e.accent)) {
      throw FormatException('Rests cannot be tied or articulated: $code');
    }
    return e;
  }

  StaffEvent copyWith({
    List<Pitch>? pitches,
    String? base,
    bool? dotted,
    bool? triplet,
    bool? tie,
    bool? staccato,
    String? dynamic,
    double? velocity,
    String? instrument,
  }) =>
      StaffEvent(
        pitches: pitches ?? this.pitches,
        base: base ?? this.base,
        dotted: dotted ?? this.dotted,
        triplet: triplet ?? this.triplet,
        tie: tie ?? this.tie,
        staccato: staccato ?? this.staccato,
        accent: accent,
        dynamic: dynamic ?? this.dynamic,
        velocityOverride: velocity ?? velocityOverride,
        instrument: instrument ?? this.instrument,
      );

  @override
  String toString() => '${isRest ? 'r' : pitches.join('+')}/$base'
      '${triplet ? 't' : ''}${dotted ? '.' : ''}${staccato ? '.s' : ''}'
      '${accent ? '>' : ''}${tie ? '~' : ''}${dynamic == null ? '' : ':$dynamic'}';
}

/// Carries each dynamic forward to the following unmarked events (so their
/// [StaffEvent.velocity] matches the last mark) and sets [instrument].
List<StaffEvent> withDynamics(List<StaffEvent> events, {String instrument = 'piano'}) {
  double? v;
  return [
    for (final e in events)
      () {
        if (e.dynamic != null) v = dynamicVelocity[e.dynamic];
        return e.copyWith(velocity: e.velocityOverride ?? v, instrument: instrument);
      }(),
  ];
}

/// Events ready for `PianoAudio.playEvents`: dynamics carried forward,
/// [instrument] set and tied notes merged into one longer event (so it
/// sounds once). Rests between are kept. [index] maps each returned event
/// back to its first source event (for a playback cursor).
({List<StaffEvent> events, List<int> index}) playList(List<StaffEvent> source,
    {String instrument = 'piano'}) {
  final src = withDynamics(source, instrument: instrument);
  final out = <StaffEvent>[];
  final index = <int>[];
  for (var i = 0; i < src.length; i++) {
    final e = src[i];
    if (i > 0 && src[i - 1].tie && !e.isRest && out.isNotEmpty && !out.last.isRest) {
      final prev = out.removeLast();
      out.add(_Merged(prev, prev.mergedBeats + e.beats, staccato: e.staccato));
      continue;
    }
    out.add(e);
    index.add(i);
  }
  return (events: out, index: index);
}

extension on StaffEvent {
  double get mergedBeats => this is _Merged ? (this as _Merged)._beats : beats;
}

/// A tied note chain played as one event of [beats] length.
class _Merged extends StaffEvent {
  _Merged(StaffEvent first, this._beats, {super.staccato})
      : super(
          pitches: first.pitches,
          base: first.base,
          dotted: first.dotted,
          triplet: first.triplet,
          accent: first.accent,
          dynamic: first.dynamic,
          velocityOverride: first.velocityOverride,
          instrument: first.instrument,
        );
  final double _beats;
  @override
  double get beats => _beats;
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
