import 'package:material_ui/material_ui.dart';

import '../lessons/model.dart';
import '../progress/progress.dart';
import '../sync/sync_service.dart';
import 'audio.dart';

/// Gives every screen access to the course, the learner's progress, sound
/// and (when accounts are on) the account sync.
class AppScope extends InheritedNotifier<Progress> {
  const AppScope({
    super.key,
    required this.course,
    required Progress progress,
    required this.audio,
    this.sync,
    required super.child,
  }) : super(notifier: progress);

  final Course course;
  final PianoAudio audio;

  /// Null when the app is built without an account server (SYNC_URL).
  final SyncService? sync;

  Progress get progress => notifier!;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      super.updateShouldNotify(oldWidget) || oldWidget.course != course || oldWidget.audio != audio ||
      oldWidget.sync != sync;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  /// Reads without subscribing to changes.
  static AppScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!;
}

extension AppContext on BuildContext {
  AppScope get app => AppScope.of(this);
}
