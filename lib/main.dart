import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_scope.dart';
import 'app/audio.dart';
import 'app/smooth_wheel.dart';
import 'app/theme.dart';
import 'lessons/model.dart';
import 'progress/progress.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

Future<void> main() async {
  // Like WidgetsFlutterBinding, with smooth mouse-wheel scrolling.
  SmoothWheelBinding.ensureInitialized();
  final progress = Progress();
  final courseFuture = Course.load(rootBundle);
  await progress.load();
  final course = await courseFuture;
  final audio = PianoAudio.instance
    ..enabled = progress.settings.sound
    ..volume = progress.settings.volume;
  // Not awaited: sounds load in the background (on the web after a tap).
  audio.init();
  runApp(LearnPianoApp(course: course, progress: progress, audio: audio));
}

final _navigator = GlobalKey<NavigatorState>();

class LearnPianoApp extends StatelessWidget {
  const LearnPianoApp({super.key, required this.course, required this.progress, required this.audio});

  final Course course;
  final Progress progress;
  final PianoAudio audio;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      course: course,
      progress: progress,
      audio: audio,
      child: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          audio
            ..enabled = progress.settings.sound
            ..volume = progress.settings.volume;
          final mode = switch (progress.settings.theme) {
            ThemePref.light => ThemeMode.light,
            ThemePref.dark => ThemeMode.dark,
            ThemePref.system => ThemeMode.system,
          };
          return MaterialApp(
            title: 'Learn Piano',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: mode,
            navigatorKey: _navigator,
            // Esc goes back a screen on desktop and the web (dialogs close
            // first, as they handle Esc themselves).
            builder: (context, child) => Actions(
              actions: {
                DismissIntent: CallbackAction<DismissIntent>(
                    onInvoke: (_) => _navigator.currentState?.maybePop()),
              },
              child: child!,
            ),
            home: const _Root(),
          );
        },
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  @override
  Widget build(BuildContext context) {
    final progress = context.app.progress;
    if (!progress.onboarded) {
      return OnboardingScreen(onDone: () => setState(() {}));
    }
    return const HomeScreen();
  }
}
