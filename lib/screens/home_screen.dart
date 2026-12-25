import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../lessons/model.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';
import 'lesson_screen.dart';
import 'practice_screen.dart';
import 'progress_screen.dart';
import 'review_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _destinations = [
    (Icons.auto_stories_rounded, Icons.auto_stories_outlined, 'Learn'),
    (Icons.piano_rounded, Icons.piano_outlined, 'Practice'),
    (Icons.insights_rounded, Icons.insights_outlined, 'Progress'),
    (Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final wide = MediaQuery.sizeOf(context).width > 900;
    final pages = [
      LearnTab(onPractice: () => setState(() => _tab = 1)),
      const PracticeTab(),
      const ProgressTab(),
      const SettingsScreen(),
    ];
    final body = AnimatedSwitcher(
      duration: Motion.medium,
      child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: p.surface,
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              labelType: NavigationRailLabelType.all,
              indicatorColor: p.mossSoft,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: Gap.xl),
                child: CoachAvatar(size: 48),
              ),
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.$2, color: p.inkSoft),
                    selectedIcon: Icon(d.$1, color: p.moss),
                    label: Text(d.$3),
                  ),
              ],
            ),
            VerticalDivider(width: 1, color: p.line),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        backgroundColor: p.surface,
        indicatorColor: p.mossSoft,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(
              icon: Icon(d.$2, color: p.inkSoft),
              selectedIcon: Icon(d.$1, color: p.moss),
              label: d.$3,
            ),
        ],
      ),
    );
  }
}

void openLesson(BuildContext context, Lesson lesson) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson)));
}

/// The course map.
class LearnTab extends StatefulWidget {
  const LearnTab({super.key, this.onPractice});

  /// Opens the Practice tab, once every lesson is done.
  final VoidCallback? onPractice;

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  /// Finished stages the learner chose to open again.
  final Set<String> _opened = {};

  bool _finished(Stage stage, Progress progress) {
    final (done, total) = progress.stageCount(stage);
    return total > 0 && done == total;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final course = app.course;
    final progress = app.progress;
    final next = progress.nextLesson(course);
    const max = 720.0;
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Readable(
              maxWidth: max,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.l, Gap.l, 0),
                child: const _TopBar(),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Readable(
              maxWidth: max,
              child: Padding(
                padding: const EdgeInsets.all(Gap.l),
                child: _TodayCard(next: next, onPractice: widget.onPractice),
              ),
            ),
          ),
          for (final (i, stage) in course.stages.indexed) ...[
            SliverToBoxAdapter(
              child: Readable(
                maxWidth: max,
                child: _StageHeader(
                  number: i + 1,
                  stage: stage,
                  folded: _finished(stage, progress) && !_opened.contains(stage.id),
                  onToggle: _finished(stage, progress)
                      ? () => setState(
                          () => _opened.contains(stage.id) ? _opened.remove(stage.id) : _opened.add(stage.id))
                      : null,
                ),
              ),
            ),
            if (!_finished(stage, progress) || _opened.contains(stage.id))
              for (final unit in stage.units)
                SliverToBoxAdapter(child: Readable(maxWidth: max, child: _UnitPath(unit: unit))),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: Gap.huge)),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 5) return 'Up late';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = context.app.progress;
    final streak = progress.streakDays;
    final goal = progress.settings.dailyMinutes;
    final today = progress.minutesToday;
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(_greeting(progress.now), maxLines: 1, style: context.text.displaySmall),
          ),
        ),
        const SizedBox(width: Gap.s),
        Tooltip(
          message: 'Today: $today of $goal minutes',
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: goal == 0 ? 0 : (today / goal).clamp(0.0, 1.0),
                  strokeWidth: 4,
                  color: p.moss,
                  backgroundColor: p.line,
                  strokeCap: StrokeCap.round,
                ),
                Icon(today >= goal ? Icons.check_rounded : Icons.schedule_rounded,
                    size: 18, color: today >= goal ? p.moss : p.inkFaint),
              ],
            ),
          ),
        ),
        const SizedBox(width: Gap.m),
        Tooltip(
          message: streak == 0 ? 'No streak yet' : 'Streak: $streak day${streak == 1 ? '' : 's'}',
          child: Pill('$streak',
              color: streak > 0 ? p.amber : p.inkFaint, icon: Icons.local_fire_department_rounded),
        ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.next, this.onPractice});
  final Lesson? next;
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.app;
    final due = app.progress.duePatterns().length;
    Unit? unit;
    for (final s in app.course.stages) {
      for (final u in s.units) {
        if (next != null && u.lessons.contains(next)) unit = u;
      }
    }
    return Panel(
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(next == null ? 'All lessons done' : 'Up next${unit == null ? '' : ' · ${unit.title}'}',
              style: context.text.labelMedium),
          const SizedBox(height: 2),
          Text(next?.title ?? 'Keep your skills fresh', style: context.text.headlineSmall),
          if (next != null && next!.goal.isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            Text(next!.goal, style: context.text.bodyMedium!.copyWith(color: p.inkSoft)),
          ],
          const SizedBox(height: Gap.l),
          BigButton(
            key: const Key('continue'),
            label: next == null ? (due > 0 ? 'Review $due idea${due == 1 ? '' : 's'}' : 'Practice') : 'Continue',
            icon: Icons.play_arrow_rounded,
            onPressed: next != null
                ? () => openLesson(context, next!)
                : due > 0
                    ? () => startReview(context)
                    : onPractice,
          ),
          if (due > 0 && next != null) ...[
            const SizedBox(height: Gap.s),
            Center(
              child: TextButton(
                onPressed: () => startReview(context),
                child: Text('Review ($due waiting)', style: TextStyle(color: p.sky)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageHeader extends StatelessWidget {
  const _StageHeader({required this.number, required this.stage, this.folded = false, this.onToggle});
  final int number;
  final Stage stage;
  final bool folded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (done, total) = context.app.progress.stageCount(stage);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.xl, Gap.xl, Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STAGE $number', style: context.text.labelMedium!.copyWith(color: p.moss)),
          const SizedBox(height: 2),
          Text(stage.title, style: context.text.displaySmall),
          if (stage.subtitle.isNotEmpty) ...[
            const SizedBox(height: Gap.xs),
            Text(stage.subtitle, style: context.text.bodyMedium!.copyWith(color: p.inkSoft)),
          ],
          const SizedBox(height: Gap.m),
          Row(
            children: [
              Expanded(child: SoftProgress(value: total == 0 ? 0 : done / total, height: 8)),
              const SizedBox(width: Gap.m),
              Text('$done / $total', style: context.text.labelMedium),
            ],
          ),
          if (onToggle != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onToggle,
                icon: Icon(folded ? Icons.expand_more_rounded : Icons.expand_less_rounded),
                label: Text(folded ? 'Finished. Show the lessons again' : 'Hide these lessons'),
              ),
            ),
        ],
      ),
    );
  }
}

class _UnitPath extends StatelessWidget {
  const _UnitPath({required this.unit});
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = context.app.progress;
    final done = unit.lessons.where((l) => progress.isDone(l.id)).length;
    final complete = unit.lessons.isNotEmpty && done == unit.lessons.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, 0),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: complete ? p.mossSoft : p.amberSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(complete ? Icons.check_rounded : Icons.music_note_rounded,
                      color: complete ? p.moss : p.amber),
                ),
                const SizedBox(width: Gap.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unit.title, style: context.text.titleLarge),
                      if (unit.subtitle.isNotEmpty) Text(unit.subtitle, style: context.text.bodySmall),
                    ],
                  ),
                ),
                if (complete)
                  Icon(Icons.check_circle_rounded, color: p.moss)
                else
                  Text('$done/${unit.lessons.length}', style: context.text.labelMedium),
              ],
            ),
            const SizedBox(height: Gap.m),
            // Lesson nodes on a gentle wave.
            LayoutBuilder(builder: (context, c) {
              final room = math.max(0.0, (c.maxWidth - _LessonNode.width) / 2);
              final amplitude = math.min(room, math.max(0.0, (c.maxWidth - _LessonNode.size) / 2) * 0.45);
              return Column(
                children: [
                  for (var i = 0; i < unit.lessons.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.s),
                      child: Align(
                        alignment: Alignment(
                            (room == 0 ? 0 : amplitude / room) *
                                const [0.0, 0.6, 1.0, 0.6, 0.0, -0.6, -1.0, -0.6][i % 8],
                            0),
                        child: _LessonNode(lesson: unit.lessons[i]),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _LessonNode extends StatelessWidget {
  const _LessonNode({required this.lesson});
  final Lesson lesson;

  static const double size = 64;
  static const double width = 180;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.app;
    final progress = app.progress;
    final done = progress.isDone(lesson.id);
    final next = progress.nextLesson(app.course)?.id == lesson.id;
    final unlocked = progress.isUnlocked(app.course, lesson);
    final result = progress.result(lesson.id);
    final color = done ? p.moss : next ? p.amber : p.line;
    final icon = done ? Icons.check_rounded : unlocked ? Icons.play_arrow_rounded : Icons.lock_rounded;
    final filled = done || next;
    final shape = BorderRadius.circular(lesson.checkpoint ? 18 : size / 2);
    return Semantics(
      button: true,
      label:
          '${lesson.title}. ${lesson.checkpoint ? 'Checkpoint. ' : ''}${done ? 'Done' : next ? 'Next lesson' : unlocked ? 'Open' : 'Locked'}',
      child: Tappable(
        onTap: () => unlocked ? openLesson(context, lesson) : _locked(context),
        builder: (context, hover) => Column(
          children: [
            if (next)
              Container(
                margin: const EdgeInsets.only(bottom: Gap.xs),
                padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: 4),
                decoration: BoxDecoration(
                  color: p.surfaceRaised,
                  borderRadius: BorderRadius.circular(Radii.s),
                  border: Border.all(color: p.line),
                ),
                child: Text('START', style: context.text.labelMedium!.copyWith(color: p.amber)),
              ),
            AnimatedScale(
              scale: hover ? 1.06 : 1,
              duration: Motion.fast,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    key: ValueKey('lesson-node-${lesson.id}'),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: filled ? color : p.surface,
                      borderRadius: shape,
                      border: filled ? null : Border.all(color: p.line, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: filled ? Color.lerp(color, Colors.black, 0.25)! : p.line,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: size * (unlocked ? 0.55 : 0.38), color: filled ? p.paper : p.inkFaint),
                  ),
                  if (lesson.checkpoint)
                    Positioned(
                      top: -8,
                      right: -8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: p.surfaceRaised,
                          shape: BoxShape.circle,
                          border: Border.all(color: filled ? color : p.line, width: 2),
                        ),
                        child: Icon(Icons.flag_rounded, size: 16, color: filled ? color : p.inkFaint),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Gap.s),
            SizedBox(
              width: width,
              child: Text(lesson.title,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium!.copyWith(color: unlocked ? p.ink : p.inkFaint)),
            ),
            if (result != null) Stars(result.stars, size: 14),
          ],
        ),
      ),
    );
  }

  void _locked(BuildContext context) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.xl),
          child: Readable(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.title, style: ctx.text.headlineMedium),
                const SizedBox(height: Gap.s),
                Text(lesson.goal, style: ctx.text.bodyLarge),
                const SizedBox(height: Gap.l),
                Text(
                  lesson.checkpoint
                      ? 'This checkpoint opens after the lessons before it. Already know this? Pass it now to test out and move on.'
                      : 'Finish the lessons before this one to open it. Already know this? You can jump ahead.',
                  style: ctx.text.bodyMedium!.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: Gap.m),
                BigButton(
                  label: lesson.checkpoint ? 'Test out' : 'Jump ahead',
                  outlined: true,
                  onPressed: () {
                    Navigator.pop(ctx);
                    openLesson(context, lesson);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
