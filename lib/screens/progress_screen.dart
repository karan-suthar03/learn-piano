import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../lessons/model.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';
import 'review_screen.dart';

/// Progress shown as habits and skills.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.app;
    final progress = app.progress;
    final total = app.course.lessons.length;
    final ideas = progress.cards.length;
    final strong = progress.strongPatterns;
    final due = progress.duePatterns().length;
    final goal = progress.settings.dailyMinutes;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Gap.l),
        children: [
          Readable(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.s, Gap.s, Gap.s, Gap.l),
                  child: Text('Your progress', style: context.text.displaySmall),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _BigStat(
                          value: '${progress.streakDays}',
                          label: 'day streak',
                          icon: Icons.local_fire_department_rounded,
                          color: p.amber),
                    ),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: _BigStat(
                          value: '${progress.totalStars}',
                          label: 'stars',
                          icon: Icons.star_rounded,
                          color: p.star),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.m),
                Row(
                  children: [
                    Expanded(
                      child: _BigStat(
                          value: '${progress.minutesToday}/$goal',
                          label: 'minutes today',
                          icon: Icons.schedule_rounded,
                          color: p.moss),
                    ),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: _BigStat(
                          value: '${progress.lessons.length}/$total',
                          label: 'lessons · ${progress.totalMinutes} min total',
                          icon: Icons.auto_stories_rounded,
                          color: p.sky),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.xl),
                Text('What you know', style: context.text.titleMedium),
                const SizedBox(height: Gap.m),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('$ideas ideas learned', style: context.text.headlineSmall)),
                          Pill('$strong solid', color: p.moss),
                        ],
                      ),
                      const SizedBox(height: Gap.s),
                      SoftProgress(value: ideas == 0 ? 0 : strong / ideas, height: 10),
                      const SizedBox(height: Gap.m),
                      Text(
                        due == 0
                            ? 'Nothing due for review. Reviews bring each idea back just before it fades.'
                            : '$due idea${due == 1 ? '' : 's'} due for review.',
                        style: context.text.bodySmall,
                      ),
                      if (due > 0) ...[
                        const SizedBox(height: Gap.l),
                        BigButton(label: 'Review $due now', color: p.sky, onPressed: () => startReview(context)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Gap.xl),
                Text('Stages', style: context.text.titleMedium),
                const SizedBox(height: Gap.m),
                for (final (i, stage) in app.course.stages.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: _StageRow(index: i, progress: progress, stage: stage),
                  ),
                const SizedBox(height: Gap.huge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({required this.index, required this.progress, required this.stage});
  final int index;
  final Progress progress;
  final Stage stage;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (done, total) = progress.stageCount(stage);
    var stars = 0;
    for (final u in stage.units) {
      for (final l in u.lessons) {
        stars += progress.result(l.id)?.stars ?? 0;
      }
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${index + 1}. ${stage.title}', style: context.text.titleMedium),
              ),
              Icon(Icons.star_rounded, size: 16, color: p.star),
              Text(' $stars', style: context.text.labelMedium),
              const SizedBox(width: Gap.m),
              Text('$done/$total', style: context.text.labelMedium),
            ],
          ),
          const SizedBox(height: Gap.s),
          SoftProgress(value: total == 0 ? 0 : done / total, height: 8),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({required this.value, required this.label, required this.icon, required this.color});
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Panel(
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(value, style: context.text.headlineMedium),
                  ),
                  Text(label, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
}
