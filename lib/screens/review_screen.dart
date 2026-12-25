import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../lessons/model.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';
import 'lesson_screen.dart';

/// Picks one exercise per due pattern: a different one from last time when
/// there is a choice, preferring exercises from lessons already finished.
List<Exercise> buildReviewSession(Course course, Progress progress, {int limit = 10, DateTime? now}) {
  final byPattern = course.byPattern;
  final lessonOf = <String, String>{
    for (final l in course.lessons)
      for (final e in l.exercises) e.id: l.id,
  };
  final out = <Exercise>[];
  for (final pattern in progress.duePatterns(now: now)) {
    if (out.length >= limit) break;
    final pool = byPattern[pattern];
    if (pool == null || pool.isEmpty) continue;
    final done = pool.where((e) => progress.isDone(lessonOf[e.id] ?? '')).toList();
    final candidates = done.isNotEmpty ? done : pool;
    final last = progress.cards[pattern]?.lastExercise;
    final fresh = candidates.where((e) => e.id != last).toList();
    final list = fresh.isNotEmpty ? fresh : candidates;
    // Rotate through the choices by how often the pattern was reviewed.
    final reviews = progress.cards[pattern]?.reviews ?? 0;
    out.add(list[reviews % list.length]);
  }
  return out;
}

/// A lesson-shaped wrapper for a review session.
Lesson reviewLesson(List<Exercise> exercises) => Lesson(
      id: 'review',
      title: 'Review',
      goal: 'Keep earlier ideas fresh.',
      exercises: exercises,
    );

/// Starts a review of everything due, or says nothing is due.
void startReview(BuildContext context) {
  final app = AppScope.read(context);
  final exercises = buildReviewSession(app.course, app.progress);
  if (exercises.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Nothing to review right now. Nice work.')));
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => LessonScreen(
      lesson: reviewLesson(exercises),
      exercises: exercises,
      title: 'Review',
      isReview: true,
    ),
  ));
}

/// What is due, with a button to start.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.app;
    final due = app.progress.duePatterns();
    final next = app.progress.nextDue;
    return Scaffold(
      backgroundColor: p.paper,
      appBar: AppBar(title: Text('Review', style: context.text.titleLarge)),
      body: SafeArea(
        child: Readable(
          maxWidth: 720,
          child: Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CoachSays(
                  due.isEmpty
                      ? 'Nothing is due right now.'
                      : '${due.length} idea${due.length == 1 ? '' : 's'} ready for a quick look.',
                  secondary: due.isEmpty && next != null
                      ? 'The next review comes up ${_when(next, app.progress.now)}.'
                      : 'A little recall now keeps it in your fingers for longer.',
                ),
                const Spacer(),
                BigButton(
                  label: due.isEmpty ? 'Back' : 'Start review',
                  icon: due.isEmpty ? null : Icons.replay_rounded,
                  onPressed: due.isEmpty ? () => Navigator.of(context).maybePop() : () => startReview(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _when(DateTime t, DateTime now) {
    final d = t.difference(now);
    if (d.inMinutes < 60) return 'in ${d.inMinutes.clamp(1, 59)} minutes';
    if (d.inHours < 24) return 'in ${d.inHours} hour${d.inHours == 1 ? '' : 's'}';
    return 'in ${d.inDays} day${d.inDays == 1 ? '' : 's'}';
  }
}
