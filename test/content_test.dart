// Checks every lesson file against the rules in docs/CONTENT_FORMAT.md.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/music/notation.dart';
import 'package:learn_piano/music/theory.dart';

const course = 'assets/course';
final lowest = Pitch.parse('C2').midi;
final highest = Pitch.parse('C7').midi;
const drills = {'name-note', 'find-key', 'interval-ear', 'chord-ear'};
final patternRe = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final index = readJson('$course/index.json');
  final stages = (index['stages'] as List).cast<Map<String, dynamic>>();

  test('index lists stages with titles and existing units', () {
    expect(stages, isNotEmpty);
    final ids = <String>{};
    for (final s in stages) {
      expect(s['id'], matches(RegExp(r'^stage\d+$')));
      expect(ids.add(s['id'] as String), isTrue, reason: 'duplicate ${s['id']}');
      expect((s['title'] as String).trim(), isNotEmpty);
      expect(s['units'] as List, isNotEmpty, reason: '${s['id']} has no units');
      for (final u in s['units'] as List) {
        expect(File('$course/$u').existsSync(), isTrue, reason: 'missing $u');
      }
    }
  });

  final ids = <String>{};
  for (final s in stages) {
    final stageId = s['id'] as String;
    final n = stageId.substring(5);
    final units = <Unit>[];
    for (final path in (s['units'] as List).cast<String>()) {
      group(path, () {
        late Unit unit;
        late Map<String, dynamic> raw;
        setUpAll(() {
          raw = readJson('$course/$path');
          unit = Unit.fromJson(raw);
          units.add(unit);
        });

        test('parses', () {
          expect(unit.lessons, isNotEmpty);
        });

        test('ids are unique and prefixed', () {
          expect(unit.id, matches(RegExp('^s${n}u\\d\\d\$')));
          expect(ids.add(unit.id), isTrue, reason: 'duplicate ${unit.id}');
          for (final l in unit.lessons) {
            expect(l.id, matches(RegExp('^${unit.id}-l\\d+\$')));
            expect(ids.add(l.id), isTrue, reason: 'duplicate ${l.id}');
            for (final e in l.exercises) {
              expect(e.id, matches(RegExp('^${l.id}-e\\d+\$')));
              expect(ids.add(e.id), isTrue, reason: 'duplicate ${e.id}');
            }
          }
        });

        test('lessons follow the style rules', () {
          for (final l in unit.lessons) {
            expect(l.exercises.length, inInclusiveRange(3, 10), reason: '${l.id} exercise count');
            if (l.intro != null) {
              expect(l.intro!.length, lessThanOrEqualTo(220), reason: '${l.id} intro');
            }
            var bangs = '!'.allMatches('${l.intro ?? ''}${l.goal}').length;
            for (final e in l.exercises) {
              bangs += '!'.allMatches(e.prompt).length;
              bangs += '!'.allMatches(e.explain ?? '').length;
              for (final h in e.hints) {
                bangs += '!'.allMatches(h).length;
              }
            }
            expect(bangs, lessThanOrEqualTo(1), reason: '${l.id} has $bangs "!"');
          }
        });

        test('exercises are valid', () {
          final rawLessons = (raw['lessons'] as List).cast<Map<String, dynamic>>();
          for (var li = 0; li < unit.lessons.length; li++) {
            final l = unit.lessons[li];
            final rawEx = (rawLessons[li]['exercises'] as List).cast<Map<String, dynamic>>();
            for (var ei = 0; ei < l.exercises.length; ei++) {
              checkExercise(l.exercises[ei], rawEx[ei]);
            }
          }
        });
      });
    }

    test('$stageId ends with a checkpoint lesson', () {
      expect(units, isNotEmpty);
      expect(units.last.lessons.last.checkpoint, isTrue,
          reason: '${units.last.lessons.last.id} should be a checkpoint');
    });
  }
}

void checkExercise(Exercise e, Map<String, dynamic> raw) {
  final id = e.id;
  expect(e.prompt.trim(), isNotEmpty, reason: '$id prompt');
  expect(e.prompt.length, lessThanOrEqualTo(110), reason: '$id prompt too long');
  if (e.explain != null) {
    expect(e.explain!.length, lessThanOrEqualTo(220), reason: '$id explain too long');
  }
  expect(e.hints.length, lessThanOrEqualTo(3), reason: '$id hints');
  if (e.pattern != null) {
    expect(e.pattern, matches(patternRe), reason: '$id pattern not kebab-case');
  }
  if (e.isTask) expect(e.pattern, isNotNull, reason: '$id task needs a pattern');

  // Keyboard range: white keys, inside C2-C7.
  expect(isBlack(e.lowKey), isFalse, reason: '$id keys start on a black key');
  expect(isBlack(e.highKey), isFalse, reason: '$id keys end on a black key');
  expect(e.lowKey, lessThan(e.highKey), reason: '$id keys');
  expect(e.lowKey, greaterThanOrEqualTo(lowest), reason: '$id keys below C2');
  expect(e.highKey, lessThanOrEqualTo(highest), reason: '$id keys above C7');

  final staff = e.staff;
  if (staff != null) {
    if (staff.keySignature != null) keySignatureCount(staff.keySignature!);
    final bar = staff.beatsPerBar;
    if (bar != null) {
      final total = staff.events.fold<double>(0, (t, ev) => t + ev.beats);
      expect(total % bar, closeTo(0, 1e-9), reason: '$id last bar not full ($total beats, $bar per bar)');
      expect(total, greaterThan(0), reason: '$id empty staff');
    }
  }

  switch (e.type) {
    case ExerciseType.choice:
      expect(raw['answer'], isA<int>(), reason: '$id choice answer must be an index');
      expect(e.options.length, greaterThanOrEqualTo(2), reason: '$id options');
      expect(e.answerIndex, inInclusiveRange(0, e.options.length - 1), reason: '$id answer index');
      expect(e.options.toSet().length, e.options.length, reason: '$id duplicate options');
    case ExerciseType.key:
    case ExerciseType.sequence:
      expect(e.answer, isNotEmpty, reason: '$id answer');
      for (final step in e.answer) {
        expect(step, isNotEmpty, reason: '$id empty step');
        if (e.anyOctave) continue;
        for (final p in step) {
          expect(p.midi, inInclusiveRange(e.lowKey, e.highKey),
              reason: '$id answer $p outside the keyboard');
        }
      }
    case ExerciseType.rhythm:
      expect(staff, isNotNull, reason: '$id rhythm needs a staff');
      expect(staff!.events, isNotEmpty, reason: '$id rhythm notes');
    case ExerciseType.drill:
      expect(drills, contains(e.drill), reason: '$id drill name');
      expect(e.pool, isNotEmpty, reason: '$id pool');
      expect(e.count, greaterThan(0), reason: '$id count');
      for (final item in e.pool) {
        switch (e.drill) {
          case 'name-note' || 'find-key':
            final p = Pitch.parse(item);
            expect(p.midi, inInclusiveRange(lowest, highest), reason: '$id pool $item');
          case 'interval-ear':
            Interval.byShort(item);
          case 'chord-ear':
            expect(chordFormulas.keys, contains(item), reason: '$id chord $item');
        }
      }
    case ExerciseType.show:
      break;
  }
}
