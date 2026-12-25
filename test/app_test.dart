import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/main.dart';
import 'package:learn_piano/progress/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

Course _course() => Course([
      Stage(id: 's1', title: 'Music itself', subtitle: 'What music is', units: [
        Unit(id: 'u1', title: 'Sound', subtitle: 'Vibration', lessons: [
          Lesson(id: 'l1', title: 'High and low', goal: 'Hear pitch.', exercises: [
            Exercise(id: 'e1', type: ExerciseType.choice, prompt: 'Which is higher?', options: ['A', 'B'], pattern: 'pitch'),
          ]),
          Lesson(id: 'l2', title: 'Loud and soft', goal: 'Hear dynamics.', exercises: [
            Exercise(id: 'e2', type: ExerciseType.choice, prompt: 'Which is louder?', options: ['A', 'B'], pattern: 'dyn'),
          ]),
        ]),
      ]),
    ]);

Future<Progress> _progress({bool onboarded = false}) async {
  SharedPreferences.setMockInitialValues({});
  final p = Progress();
  await p.load();
  if (onboarded) p.finishOnboarding();
  return p;
}

void main() {
  testWidgets('first run shows onboarding, then home', (tester) async {
    final progress = await _progress();
    await tester.pumpWidget(LearnPianoApp(course: _course(), progress: progress, audio: PianoAudio.silent()));
    await tester.pumpAndSettle();
    expect(find.text('Learn piano, calmly'), findsOneWidget);
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A digital keyboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('START LEARNING'));
    await tester.pumpAndSettle();
    expect(progress.onboarded, isTrue);
    expect(progress.settings.instrument, Instrument.digital);
    expect(find.text('Music itself'), findsOneWidget);
    expect(find.text('High and low'), findsWidgets);
  });

  testWidgets('tabs open', (tester) async {
    final progress = await _progress(onboarded: true);
    await tester.pumpWidget(LearnPianoApp(course: _course(), progress: progress, audio: PianoAudio.silent()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice').last);
    await tester.pumpAndSettle();
    expect(find.text('Treble notes'), findsOneWidget);
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(find.text('Your progress'), findsOneWidget);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Start over'), findsOneWidget);
  });
}
