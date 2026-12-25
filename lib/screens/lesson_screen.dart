import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/audio.dart';
import '../app/theme.dart';
import '../lessons/model.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';
import 'exercise_view.dart';
import 'lesson_complete_screen.dart';

/// Stars for a lesson from the share of tasks right first time.
int starsFor(double accuracy) => accuracy >= 0.9
    ? 3
    : accuracy >= 0.7
        ? 2
        : 1;

/// Spaced-review grade for one task.
Recall recallFor(ExerciseOutcome o) => o.firstTry
    ? Recall.good
    : o.mistakes == 0
        ? Recall.hard
        : Recall.again;

class _Item {
  const _Item(this.exercise, {this.retry = false});
  final Exercise exercise;
  final bool retry;
}

/// Plays a lesson: an intro card, the exercises in order (missed ones come
/// back once at the end), then the results.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    this.exercises,
    this.title,
    this.isReview = false,
  });

  final Lesson lesson;

  /// Overrides the lesson's exercises (reviews).
  final List<Exercise>? exercises;
  final String? title;
  final bool isReview;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<_Item> _queue = [
    for (final e in widget.exercises ?? widget.lesson.exercises) _Item(e)
  ];
  bool _intro = true;
  int _index = 0;
  final Map<String, ExerciseOutcome> _first = {};
  final Map<String, bool> _retryFirstTry = {};
  final Stopwatch _clock = Stopwatch();
  bool _finished = false;

  String get _title => widget.title ?? widget.lesson.title;

  @override
  void initState() {
    super.initState();
    final noIntro = widget.isReview && widget.lesson.intro == null;
    if (noIntro) _start();
  }

  void _start() {
    _clock.start();
    setState(() => _intro = false);
  }

  void _onOutcome(_Item item, ExerciseOutcome o) {
    final e = item.exercise;
    if (!e.isTask) return;
    if (item.retry) {
      _retryFirstTry[e.id] = o.firstTry;
    } else {
      _first.putIfAbsent(e.id, () => o);
    }
  }

  void _onDone(_Item item, bool firstTry) {
    final e = item.exercise;
    if (e.isTask && !item.retry && !firstTry) {
      _queue.add(_Item(e, retry: true));
    }
    if (_index + 1 < _queue.length) {
      setState(() => _index++);
    } else {
      _complete();
    }
  }

  void _complete() {
    if (_finished) return;
    _finished = true;
    _clock.stop();
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    final tasks = _queue.where((i) => !i.retry && i.exercise.isTask).toList();
    final right = tasks.where((i) => _first[i.exercise.id]?.firstTry ?? false).length;
    final accuracy = tasks.isEmpty ? 1.0 : right / tasks.length;
    final stars = starsFor(accuracy);
    final progress = scope?.progress;
    var patterns = 0;
    if (progress != null) {
      if (!widget.isReview) {
        progress.recordLesson(widget.lesson.id, stars: stars, accuracy: accuracy);
      }
      for (final i in tasks) {
        final e = i.exercise;
        final o = _first[e.id];
        if (e.pattern == null || o == null) continue;
        patterns++;
        progress.recordPattern(e.pattern!, recallFor(o), exerciseId: e.id);
      }
      progress.addPracticeSeconds(_clock.elapsed.inSeconds);
    }
    (scope?.audio ?? PianoAudio.instance).sfx(Sfx.lessonComplete);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => LessonCompleteScreen(
        title: _title,
        stars: stars,
        accuracy: accuracy,
        duration: _clock.elapsed,
        patterns: patterns,
        isReview: widget.isReview,
      ),
    ));
  }

  Future<bool> _confirmExit() async {
    if (_intro) return true;
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.palette.surface,
        title: Text('Leave this lesson?', style: ctx.text.headlineSmall),
        content: Text('Your progress in this lesson won\'t be saved.',
            style: ctx.text.bodyMedium),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep going')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Leave', style: TextStyle(color: ctx.palette.clay))),
        ],
      ),
    );
    return r ?? false;
  }

  Future<void> _leave() async {
    if (await _confirmExit() && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = _queue.length;
    final progress = _intro ? 0.0 : _index / total;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: p.paper,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.s, Gap.s, Gap.l, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Leave',
                      icon: Icon(Icons.close_rounded, color: p.inkSoft),
                      onPressed: _leave,
                    ),
                    Expanded(child: SoftProgress(value: progress)),
                    if (!_intro && _queue[_index].retry) ...[
                      const SizedBox(width: Gap.m),
                      Pill('One more time', color: p.amber, icon: Icons.replay_rounded),
                    ],
                  ],
                ),
              ),
              Expanded(child: _intro ? _introCard() : _exercise()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exercise() {
    final item = _queue[_index];
    return ExerciseView(
      key: ValueKey('$_index-${item.exercise.id}'),
      exercise: item.exercise,
      onOutcome: (o) => _onOutcome(item, o),
      onDone: (ok) => _onDone(item, ok),
    );
  }

  Widget _introCard() {
    final p = context.palette;
    final l = widget.lesson;
    final tasks = _queue.where((i) => i.exercise.isTask).length;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, ev) {
        if (ev is KeyDownEvent &&
            (ev.logicalKey == LogicalKeyboardKey.space ||
                ev.logicalKey == LogicalKeyboardKey.enter)) {
          _start();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Readable(
        child: Padding(
          padding: const EdgeInsets.all(Gap.xl),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CoachAvatar(size: 64),
                        const SizedBox(height: Gap.l),
                        if (l.checkpoint)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Gap.s),
                            child: Pill('Checkpoint', color: p.plum, icon: Icons.flag_rounded),
                          ),
                        if (widget.isReview)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Gap.s),
                            child: Pill('Review', color: p.sky, icon: Icons.history_rounded),
                          ),
                        Text(_title, style: context.text.displaySmall),
                        if (l.goal.isNotEmpty) ...[
                          const SizedBox(height: Gap.s),
                          Text(l.goal,
                              style: context.text.titleMedium!.copyWith(color: p.inkSoft)),
                        ],
                        if (l.intro != null) ...[
                          const SizedBox(height: Gap.l),
                          Panel(child: Text(l.intro!, style: context.text.bodyLarge)),
                        ],
                        const SizedBox(height: Gap.l),
                        Text('$tasks ${tasks == 1 ? 'task' : 'tasks'}, a few minutes',
                            style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
              BigButton(label: 'Start', onPressed: _start),
            ],
          ),
        ),
      ),
    );
  }
}
