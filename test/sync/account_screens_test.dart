// Widget tests for the sign-in-first flow: the first screen when the app has
// an account server, a saved session, and logging out from Settings.
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/main.dart';
import 'package:learn_piano/progress/progress.dart';
import 'package:learn_piano/screens/home_screen.dart';
import 'package:learn_piano/screens/onboarding_screen.dart';
import 'package:learn_piano/screens/settings_screen.dart';
import 'package:learn_piano/sync/api.dart';
import 'package:learn_piano/sync/sync_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';

Course _course() => Course([
      Stage(id: 's1', title: 'Music itself', subtitle: 'What music is', units: [
        Unit(id: 'u1', title: 'Sound', subtitle: 'Vibration', lessons: [
          Lesson(id: 'l1', title: 'High and low', goal: 'Hear pitch.', exercises: [
            Exercise(id: 'e1', type: ExerciseType.choice, prompt: 'Which is higher?', options: ['A', 'B'], pattern: 'pitch'),
          ]),
        ]),
      ]),
    ]);

/// Lets async work (the fake server, storage) finish between frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  late FakeServer server;

  Future<(Progress, SyncService)> boot(WidgetTester tester, {bool onboarded = true}) async {
    SharedPreferences.setMockInitialValues({});
    server = FakeServer();
    return (await tester.runAsync(() async {
      final p = Progress();
      await p.load();
      p.onboarded = onboarded;
      final s = SyncService(
        api: PianoApi('https://piano.test', client: server.client()),
        progress: p,
        debounce: Duration.zero,
        interval: Duration.zero,
      );
      await s.start();
      return (p, s);
    }))!;
  }

  Widget app(Progress p, SyncService? s) =>
      LearnPianoApp(course: _course(), progress: p, audio: PianoAudio.silent(), sync: s);

  testWidgets('the first screen asks for an account; progress comes along; log out goes back',
      (tester) async {
    final (p, s) = await boot(tester);
    p.recordLesson('l1', stars: 3, accuracy: 1);
    await tester.pumpWidget(app(p, s));
    await settle(tester);
    expect(find.byKey(const Key('account-gate')), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.enterText(find.byKey(const Key('account-email')), 'ann@example.test');
    await tester.enterText(find.byKey(const Key('account-password')), 'short');
    await tester.tap(find.byKey(const Key('account-submit')));
    await settle(tester);
    expect(find.text('Use a password of at least 8 characters.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('account-password')), 'a good password');
    await tester.tap(find.byKey(const Key('account-submit')));
    await settle(tester);
    expect(s.signedIn, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    final saved = server.records.values.single['data'] as Map;
    expect((saved['lessons'] as Map).keys, contains('l1'));

    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    await settle(tester);
    expect(find.text('ann@example.test'), findsOneWidget);
    expect(find.byKey(const Key('account-delete')), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-logout')));
    await settle(tester);
    expect(s.signedIn, isFalse);
    expect(p.lessons, isEmpty);
    expect(find.byKey(const Key('account-gate')), findsOneWidget);
  });

  testWidgets('a new account goes on to the welcome questions', (tester) async {
    final (p, s) = await boot(tester, onboarded: false);
    await tester.pumpWidget(app(p, s));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('account-email')), 'bob@example.test');
    await tester.enterText(find.byKey(const Key('account-password')), 'a good password');
    await tester.tap(find.byKey(const Key('account-submit')));
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('a saved session goes straight in, also offline', (tester) async {
    final (p, s) = await boot(tester);
    await tester.runAsync(() => s.signUp('ann@example.test', 'a good password'));
    server.online = false;
    await tester.pumpWidget(app(p, s));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('account-gate')), findsNothing);
  });

  testWidgets('without a server address there is no account screen or section', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress();
    await tester.runAsync(p.load);
    p.onboarded = true;
    await tester.pumpWidget(app(p, null));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    await settle(tester);
    expect(find.byKey(const Key('account-logout')), findsNothing);
  });
}
