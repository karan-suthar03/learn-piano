import 'dart:convert';

import 'package:flutter/services.dart';

import '../music/notation.dart';
import '../music/theory.dart';

/// The whole course outline. Unit files are loaded when needed.
class Course {
  Course(this.stages);
  final List<Stage> stages;

  static Future<Course> load(AssetBundle bundle) async {
    final index = jsonDecode(await bundle.loadString('assets/course/index.json'))
        as Map<String, dynamic>;
    final stages = <Stage>[];
    for (final s in index['stages'] as List) {
      final m = s as Map<String, dynamic>;
      final units = <Unit>[];
      for (final path in m['units'] as List) {
        final j = jsonDecode(await bundle.loadString('assets/course/$path'))
            as Map<String, dynamic>;
        units.add(Unit.fromJson(j));
      }
      stages.add(Stage(
        id: m['id'] as String,
        title: m['title'] as String,
        subtitle: (m['subtitle'] as String?) ?? '',
        units: units,
      ));
    }
    return Course(stages);
  }

  Iterable<Lesson> get lessons sync* {
    for (final s in stages) {
      for (final u in s.units) {
        yield* u.lessons;
      }
    }
  }

  Lesson? lessonById(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// Every task exercise by pattern (for spaced review).
  Map<String, List<Exercise>> get byPattern {
    final m = <String, List<Exercise>>{};
    for (final l in lessons) {
      for (final e in l.exercises) {
        if (e.pattern != null && e.type != ExerciseType.show) {
          (m[e.pattern!] ??= []).add(e);
        }
      }
    }
    return m;
  }
}

class Stage {
  Stage({required this.id, required this.title, required this.subtitle, required this.units});
  final String id;
  final String title;
  final String subtitle;
  final List<Unit> units;
}

class Unit {
  Unit({required this.id, required this.title, required this.subtitle, required this.lessons});
  final String id;
  final String title;
  final String subtitle;
  final List<Lesson> lessons;

  factory Unit.fromJson(Map<String, dynamic> j) => Unit(
        id: j['id'] as String,
        title: j['title'] as String,
        subtitle: (j['subtitle'] as String?) ?? '',
        lessons: [for (final l in j['lessons'] as List) Lesson.fromJson(l as Map<String, dynamic>)],
      );
}

class Lesson {
  Lesson({
    required this.id,
    required this.title,
    required this.goal,
    this.intro,
    this.checkpoint = false,
    required this.exercises,
  });
  final String id;
  final String title;
  final String goal;
  final String? intro;
  final bool checkpoint;
  final List<Exercise> exercises;

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        title: j['title'] as String,
        goal: (j['goal'] as String?) ?? '',
        intro: j['intro'] as String?,
        checkpoint: (j['checkpoint'] as bool?) ?? false,
        exercises: [
          for (final e in j['exercises'] as List) Exercise.fromJson(e as Map<String, dynamic>)
        ],
      );
}

enum ExerciseType { show, key, sequence, choice, rhythm, drill, degree }

enum KeyMark { focus, good, hint }

/// One step of a lesson. See docs/CONTENT_FORMAT.md.
class Exercise {
  Exercise({
    required this.id,
    required this.type,
    required this.prompt,
    this.hints = const [],
    this.explain,
    this.pattern,
    this.lowKey = 48,
    this.highKey = 72,
    this.labels = false,
    this.marks = const {},
    this.staff,
    this.play = const [],
    this.answer = const [],
    this.anyOctave = false,
    this.options = const [],
    this.answerIndex = 0,
    this.bpm = 80,
    this.countIn,
    this.tolerance = 140,
    this.drill,
    this.pool = const [],
    this.count = 10,
    this.clef = Clef.treble,
    this.instrument = 'piano',
    this.optionPlay = const [],
    this.key,
    this.tempoMode = false,
  });

  final String id;
  final ExerciseType type;
  final String prompt;
  final List<String> hints;
  final String? explain;
  final String? pattern;

  /// Keyboard range shown, as MIDI numbers (inclusive).
  final int lowKey;
  final int highKey;
  final bool labels;

  /// Keys to tint, by MIDI number.
  final Map<int, KeyMark> marks;
  final Staff? staff;

  /// Events to hear on the Listen button.
  final List<StaffEvent> play;

  /// key / sequence: each step is one or more pitches (a chord).
  final List<List<Pitch>> answer;
  final bool anyOctave;

  /// choice
  final List<String> options;
  final int answerIndex;

  /// rhythm
  final int bpm;
  final int? countIn;
  final int tolerance;

  /// drill
  final String? drill;
  final List<String> pool;
  final int count;
  final Clef clef;

  /// Timbre for Listen buttons: `piano`, `soft`, `organ`, `bell`, `pure`.
  final String instrument;

  /// choice: optional events per option, heard by tapping its speaker.
  final List<List<StaffEvent>> optionPlay;

  /// degree: major key name (e.g. "G") whose cadence sets the tonic.
  final String? key;

  /// sequence: also score the timing against [bpm] (default: wait mode,
  /// no timing pressure).
  final bool tempoMode;

  bool get isTask => type != ExerciseType.show;

  /// degree: answered by choosing among [options] instead of a key tap.
  bool get degreeByChoice => type == ExerciseType.degree && options.isNotEmpty;

  /// [events] ready for playback with this exercise's [instrument], ties
  /// merged and dynamics applied.
  List<StaffEvent> playable(List<StaffEvent> events) =>
      playList(events, instrument: instrument).events;

  /// degree: the I-IV-V-I cadence in [key] followed by [play].
  List<StaffEvent> get degreePlay => [...cadence(key ?? 'C'), ...play];

  /// Does a pressed key match one expected pitch?
  bool matches(int midi, Pitch expected) =>
      anyOctave ? midi % 12 == expected.midi % 12 : midi == expected.midi;

  factory Exercise.fromJson(Map<String, dynamic> j) {
    final type = ExerciseType.values.byName(j['type'] as String);
    var low = 48, high = 72;
    final keys = j['keys'] as String?;
    if (keys != null) {
      final p = keys.split('-');
      low = Pitch.parse(p[0]).midi;
      high = Pitch.parse(p[1]).midi;
    }
    final answer = <List<Pitch>>[];
    var answerIndex = 0;
    final a = j['answer'];
    if (a is List) {
      for (final s in a) {
        answer.add([for (final p in (s as String).split('+')) Pitch.parse(p)]);
      }
    } else if (a is int) {
      answerIndex = a;
    }
    return Exercise(
      id: j['id'] as String,
      type: type,
      prompt: j['prompt'] as String,
      hints: [for (final h in (j['hints'] as List? ?? const [])) h as String],
      explain: j['explain'] as String?,
      pattern: j['pattern'] as String?,
      lowKey: low,
      highKey: high,
      labels: (j['labels'] as bool?) ?? false,
      marks: {
        for (final e in ((j['marks'] as Map?) ?? const {}).entries)
          Pitch.parse(e.key as String).midi: KeyMark.values.byName(e.value as String)
      },
      staff: j['staff'] == null ? null : Staff.fromJson(j['staff'] as Map<String, dynamic>),
      play: [for (final e in (j['play'] as List? ?? const [])) StaffEvent.parse(e as String)],
      answer: answer,
      anyOctave: (j['anyOctave'] as bool?) ?? type == ExerciseType.degree,
      options: [for (final o in (j['options'] as List? ?? const [])) o as String],
      answerIndex: answerIndex,
      bpm: (j['bpm'] as int?) ?? 80,
      countIn: j['countIn'] as int?,
      tolerance: (j['tolerance'] as int?) ?? 140,
      drill: j['drill'] as String?,
      pool: [for (final o in (j['pool'] as List? ?? const [])) o as String],
      count: (j['count'] as int?) ?? 10,
      clef: Clef.values.byName((j['clef'] as String?) ?? 'treble'),
      instrument: (j['instrument'] as String?) ?? 'piano',
      optionPlay: [
        for (final o in (j['optionPlay'] as List? ?? const []))
          [for (final ev in o as List) StaffEvent.parse(ev as String)]
      ],
      key: j['key'] as String?,
      tempoMode: (j['tempoMode'] as bool?) ?? j['mode'] == 'tempo',
    );
  }
}

/// Tonic of a major key in a comfortable octave (C3..B3 or C4..E4).
Pitch tonicOf(String majorKey) {
  keySignatureCount(majorKey); // validates
  final t = Pitch.parse('${majorKey}4');
  return t.letter <= 2 ? t : Pitch(t.letter, t.accidental, 3);
}

/// I-IV-V-I in [majorKey] (block chords, last one longer, then a rest).
List<StaffEvent> cadence(String majorKey) {
  final t = tonicOf(majorKey);
  List<Pitch> triad(String iv) => chord(transpose(t, Interval.byShort(iv)), 'major');
  final v = [for (final p in triad('P5')) Pitch(p.letter, p.accidental, p.octave - 1)];
  return [
    StaffEvent(pitches: triad('P1'), base: 'q'),
    StaffEvent(pitches: triad('P4'), base: 'q'),
    StaffEvent(pitches: v, base: 'q'),
    StaffEvent(pitches: triad('P1'), base: 'h'),
    const StaffEvent(pitches: [], base: 'q'),
  ];
}

/// Scale degree (1-7) of [p] in [majorKey], or null if not in the scale.
int? scaleDegree(Pitch p, String majorKey) {
  final sc = scale(tonicOf(majorKey), 'major');
  final i = sc.indexWhere((s) => s.midi % 12 == p.midi % 12);
  return i < 0 ? null : i + 1;
}
