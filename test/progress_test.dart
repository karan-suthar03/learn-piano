import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/progress/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

Lesson _lesson(String id, {String? pattern}) => Lesson(
      id: id,
      title: id,
      goal: '',
      exercises: [Exercise(id: '$id-e1', type: ExerciseType.choice, prompt: '?', pattern: pattern ?? 'p-$id')],
    );

Course fakeCourse() => Course([
      Stage(id: 's1', title: 'One', subtitle: '', units: [
        Unit(id: 'u1', title: 'U1', subtitle: '', lessons: [_lesson('a'), _lesson('b')]),
      ]),
      Stage(id: 's2', title: 'Two', subtitle: '', units: [
        Unit(id: 'u2', title: 'U2', subtitle: '', lessons: [_lesson('c'), _lesson('d')]),
      ]),
    ]);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('lessons unlock in order', () async {
    final c = fakeCourse();
    final p = Progress();
    await p.load();
    final [a, b, cc, d] = c.lessons.toList();
    expect(p.isUnlocked(c, a), isTrue);
    expect(p.isUnlocked(c, b), isFalse);
    expect(p.nextLesson(c)?.id, 'a');
    p.recordLesson('a', stars: 2, accuracy: 0.7);
    expect(p.isUnlocked(c, b), isTrue);
    expect(p.isUnlocked(c, cc), isFalse);
    p.recordLesson('b', stars: 3, accuracy: 1);
    expect(p.isUnlocked(c, cc), isTrue);
    expect(p.isUnlocked(c, d), isFalse);
    expect(p.nextLesson(c)?.id, 'c');
  });

  test('record lesson keeps the best result', () async {
    final p = Progress();
    await p.load();
    p.recordLesson('a', stars: 3, accuracy: 0.9);
    p.recordLesson('a', stars: 1, accuracy: 0.4);
    expect(p.result('a')!.stars, 3);
    expect(p.result('a')!.accuracy, 0.9);
    expect(p.totalStars, 3);
    expect(p.practisedToday, isTrue);
  });

  test('testing out of a stage opens the next one', () async {
    final c = fakeCourse();
    final p = Progress();
    await p.load();
    final cc = c.lessonById('c')!;
    expect(p.isUnlocked(c, cc), isFalse);
    p.testOut(c.stages.first);
    expect(p.isUnlocked(c, c.lessonById('b')!), isTrue);
    expect(p.isUnlocked(c, cc), isTrue);
    expect(p.isUnlocked(c, c.lessonById('d')!), isFalse);
  });

  test('FSRS schedules patterns and brings them back', () async {
    var now = DateTime(2026, 3, 1, 9);
    final p = Progress(clock: () => now);
    await p.load();
    p.recordPattern('treble-c', Recall.good, exerciseId: 'x');
    p.recordPattern('bass-g', Recall.again);
    // Nothing due straight away... except the lapse after its short step.
    expect(p.duePatterns(), isEmpty);
    expect(p.duePatterns(now: now.add(const Duration(minutes: 11))), contains('bass-g'));
    final later = now.add(const Duration(days: 30));
    expect(p.duePatterns(now: later), containsAll(['treble-c', 'bass-g']));
    expect(p.cards['treble-c']!.lastExercise, 'x');
    expect(p.cards['bass-g']!.lapses, 1);
  });

  test('streak and practice minutes', () async {
    var now = DateTime(2026, 3, 1, 9);
    final p = Progress(clock: () => now);
    await p.load();
    expect(p.streakDays, 0);
    p.addPracticeSeconds(90);
    p.addPracticeSeconds(60);
    expect(p.minutesToday, 2);
    now = DateTime(2026, 3, 2, 20);
    expect(p.streakDays, 1); // yesterday still counts
    p.addPracticeSeconds(30);
    expect(p.streakDays, 2);
    expect(p.minutesToday, 0);
    now = DateTime(2026, 3, 5);
    expect(p.streakDays, 0);
  });

  test('saves and loads through SharedPreferences', () async {
    final p = Progress();
    await p.load();
    p.settings
      ..sound = false
      ..volume = 0.3
      ..showLabels = true
      ..theme = ThemePref.dark
      ..instrument = Instrument.digital;
    p.recordLesson('a', stars: 2, accuracy: 0.5);
    p.recordPattern('pat', Recall.hard);
    p.finishOnboarding();
    await Future<void>.delayed(Duration.zero);

    final q = Progress();
    await q.load();
    expect(q.onboarded, isTrue);
    expect(q.result('a')!.stars, 2);
    expect(q.cards.keys, ['pat']);
    expect(q.settings.sound, isFalse);
    expect(q.settings.volume, 0.3);
    expect(q.settings.showLabels, isTrue);
    expect(q.settings.theme, ThemePref.dark);
    expect(q.settings.instrument, Instrument.digital);
  });

  test('export, import and reset', () async {
    final p = Progress();
    await p.load();
    p.recordLesson('a', stars: 3, accuracy: 1);
    final backup = p.export();
    await p.reset();
    expect(p.lessons, isEmpty);
    expect(p.onboarded, isFalse);
    expect(await p.import('not json'), isFalse);
    expect(await p.import(backup), isTrue);
    expect(p.result('a')!.stars, 3);
  });
}
