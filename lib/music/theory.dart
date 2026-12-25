import 'dart:math' as math;

// Pitches, intervals, scales and chords.
//
// A pitch is a MIDI number (middle C = C4 = 60). Spelled names such as "C#4",
// "Bb3" and "F##5" are parsed with [Pitch.parse]; the spelling matters for the
// staff (C# and Db sit on different lines) but not for the keyboard.

/// Letters in order, with their semitone offset from C.
const letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];
const _letterSemis = [0, 2, 4, 5, 7, 9, 11];

/// One spelled note, such as E♭4.
class Pitch {
  const Pitch(this.letter, this.accidental, this.octave);

  /// 0 = C ... 6 = B.
  final int letter;

  /// -2 = double flat ... 2 = double sharp.
  final int accidental;
  final int octave;

  static final _re = RegExp(r'^([A-Ga-g])(##|#|bb|b|x|n)?(-?\d)$');

  /// "C4", "F#3", "Bb5", "Ex2" (x = double sharp).
  static Pitch parse(String s) {
    final m = _re.firstMatch(s.trim());
    if (m == null) throw FormatException('Not a pitch: $s');
    final letter = letters.indexOf(m.group(1)!.toUpperCase());
    final acc = switch (m.group(2)) {
      '#' => 1,
      '##' || 'x' => 2,
      'b' => -1,
      'bb' => -2,
      _ => 0,
    };
    return Pitch(letter, acc, int.parse(m.group(3)!));
  }

  /// The plainest spelling of a MIDI number (sharps unless [flats]).
  factory Pitch.fromMidi(int midi, {bool flats = false}) {
    final pc = midi % 12;
    final octave = midi ~/ 12 - 1;
    var i = _letterSemis.indexOf(pc);
    if (i >= 0) return Pitch(i, 0, octave);
    if (flats) {
      i = _letterSemis.indexOf(pc + 1);
      return Pitch(i, -1, octave);
    }
    i = _letterSemis.indexOf(pc - 1);
    return Pitch(i, 1, octave);
  }

  int get midi => (octave + 1) * 12 + _letterSemis[letter] + accidental;

  /// Diatonic step number: C4 = 28, D4 = 29 ... used for staff positions.
  int get step => octave * 7 + letter;

  String get letterName => letters[letter];

  String get accidentalText => switch (accidental) {
        1 => '#',
        2 => 'x',
        -1 => 'b',
        -2 => 'bb',
        _ => '',
      };

  /// Pretty form with ♯ ♭ for the UI, e.g. "F♯".
  String get display =>
      letterName +
      switch (accidental) {
        1 => '♯',
        2 => '𝄪',
        -1 => '♭',
        -2 => '𝄫',
        _ => '',
      };

  @override
  String toString() => '$letterName$accidentalText$octave';

  @override
  bool operator ==(Object other) =>
      other is Pitch &&
      other.letter == letter &&
      other.accidental == accidental &&
      other.octave == octave;

  @override
  int get hashCode => Object.hash(letter, accidental, octave);
}

/// Is this MIDI note a black key?
bool isBlack(int midi) => const [1, 3, 6, 8, 10].contains(midi % 12);

/// Frequency in Hz (A4 = 440).
double frequency(int midi) => 440.0 * math.pow(2, (midi - 69) / 12);

/// Intervals by name: semitones and letter steps.
class Interval {
  const Interval(this.name, this.short, this.semis, this.steps);
  final String name;
  final String short;
  final int semis;
  final int steps;

  static const all = [
    Interval('unison', 'P1', 0, 0),
    Interval('minor 2nd', 'm2', 1, 1),
    Interval('major 2nd', 'M2', 2, 1),
    Interval('minor 3rd', 'm3', 3, 2),
    Interval('major 3rd', 'M3', 4, 2),
    Interval('perfect 4th', 'P4', 5, 3),
    Interval('tritone', 'TT', 6, 3),
    Interval('perfect 5th', 'P5', 7, 4),
    Interval('minor 6th', 'm6', 8, 5),
    Interval('major 6th', 'M6', 9, 5),
    Interval('minor 7th', 'm7', 10, 6),
    Interval('major 7th', 'M7', 11, 6),
    Interval('octave', 'P8', 12, 7),
  ];

  static Interval byShort(String s) => all.firstWhere((i) => i.short == s,
      orElse: () => throw FormatException('Unknown interval $s'));
}

/// Spell the note [iv] above [p] (correct letter, then accidental).
Pitch transpose(Pitch p, Interval iv) {
  final step = p.step + iv.steps;
  final letter = step % 7;
  final octave = step ~/ 7;
  final natural = Pitch(letter, 0, octave).midi;
  return Pitch(letter, p.midi + iv.semis - natural, octave);
}

/// Scale and chord formulas, as interval short names from the root.
const scaleFormulas = {
  'major': ['P1', 'M2', 'M3', 'P4', 'P5', 'M6', 'M7'],
  'natural-minor': ['P1', 'M2', 'm3', 'P4', 'P5', 'm6', 'm7'],
  'harmonic-minor': ['P1', 'M2', 'm3', 'P4', 'P5', 'm6', 'M7'],
  'melodic-minor': ['P1', 'M2', 'm3', 'P4', 'P5', 'M6', 'M7'],
  'major-pentatonic': ['P1', 'M2', 'M3', 'P5', 'M6'],
  'minor-pentatonic': ['P1', 'm3', 'P4', 'P5', 'm7'],
  'blues': ['P1', 'm3', 'P4', 'TT', 'P5', 'm7'],
  'dorian': ['P1', 'M2', 'm3', 'P4', 'P5', 'M6', 'm7'],
  'mixolydian': ['P1', 'M2', 'M3', 'P4', 'P5', 'M6', 'm7'],
};

const chordFormulas = {
  'major': ['P1', 'M3', 'P5'],
  'minor': ['P1', 'm3', 'P5'],
  'diminished': ['P1', 'm3', 'TT'],
  'augmented': ['P1', 'M3', 'm6'],
  'sus2': ['P1', 'M2', 'P5'],
  'sus4': ['P1', 'P4', 'P5'],
  'dominant-7': ['P1', 'M3', 'P5', 'm7'],
  'major-7': ['P1', 'M3', 'P5', 'M7'],
  'minor-7': ['P1', 'm3', 'P5', 'm7'],
  'half-diminished-7': ['P1', 'm3', 'TT', 'm7'],
  'diminished-7': ['P1', 'm3', 'TT', 'M6'],
};

List<Pitch> buildFrom(Pitch root, List<String> formula) {
  // TT spelled as an augmented 4th in scales (blues), diminished 5th in chords
  // is a nicety we skip: TT is spelled as a raised 4th letter step.
  return [for (final s in formula) transpose(root, Interval.byShort(s))];
}

List<Pitch> scale(Pitch root, String kind) =>
    buildFrom(root, scaleFormulas[kind]!);

List<Pitch> chord(Pitch root, String kind) {
  final f = chordFormulas[kind]!;
  return [
    for (final s in f)
      // In chords the tritone is a diminished 5th, and M6 in dim7 is a dim 7th.
      if (s == 'TT')
        transpose(root, const Interval('dim 5th', 'd5', 6, 4))
      else if (s == 'M6' && kind == 'diminished-7')
        transpose(root, const Interval('dim 7th', 'd7', 9, 6))
      else
        transpose(root, Interval.byShort(s)),
  ];
}
