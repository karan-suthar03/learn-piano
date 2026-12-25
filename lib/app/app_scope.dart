import 'package:material_ui/material_ui.dart';

import '../lessons/model.dart';
import '../progress/progress.dart';
import 'audio.dart';

/// Gives every screen access to the course, the learner's progress and sound.
class AppScope extends InheritedNotifier<Progress> {
  const AppScope({
    super.key,
    required this.course,
    required Progress progress,
    required this.audio,
    required super.child,
  }) : super(notifier: progress);

  final Course course;
  final PianoAudio audio;

  Progress get progress => notifier!;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      super.updateShouldNotify(oldWidget) || oldWidget.course != course || oldWidget.audio != audio;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  /// Reads without subscribing to changes.
  static AppScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!;
}

extension AppContext on BuildContext {
  AppScope get app => AppScope.of(this);
}
