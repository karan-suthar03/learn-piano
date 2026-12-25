import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../ui/widgets.dart';

class LessonCompleteScreen extends StatelessWidget {
  const LessonCompleteScreen({
    super.key,
    required this.title,
    required this.stars,
    required this.accuracy,
    this.duration = Duration.zero,
    this.patterns = 0,
    this.isReview = false,
  });

  final String title;
  final int stars;
  final double accuracy;
  final Duration duration;
  final int patterns;
  final bool isReview;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final minutes = duration.inSeconds / 60;
    final pct = (accuracy * 100).round();
    final headline = isReview
        ? 'Review done'
        : stars == 3
            ? 'Lesson complete'
            : 'Lesson done';
    final sub = stars == 3
        ? 'Clean and steady.'
        : 'The trickier parts will come back in your reviews, so they stick.';
    void close() => Navigator.of(context).pop();
    return Focus(
      autofocus: true,
      onKeyEvent: (_, ev) {
        if (ev is KeyDownEvent &&
            (ev.logicalKey == LogicalKeyboardKey.space ||
                ev.logicalKey == LogicalKeyboardKey.enter ||
                ev.logicalKey == LogicalKeyboardKey.escape)) {
          close();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: p.paper,
        body: SafeArea(
          child: Readable(
            child: Padding(
              padding: const EdgeInsets.all(Gap.xl),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.5, end: 1),
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.elasticOut,
                              builder: (_, s, child) => Transform.scale(scale: s, child: child),
                              child: const CoachAvatar(size: 96, mood: CoachMood.happy),
                            ),
                            const SizedBox(height: Gap.xl),
                            Text(headline,
                                style: context.text.displaySmall, textAlign: TextAlign.center),
                            const SizedBox(height: Gap.s),
                            Text(title,
                                style: context.text.titleSmall, textAlign: TextAlign.center),
                            const SizedBox(height: Gap.l),
                            _AnimatedStars(stars),
                            const SizedBox(height: Gap.l),
                            Text(sub,
                                style: context.text.bodyLarge!.copyWith(color: p.inkSoft),
                                textAlign: TextAlign.center),
                            const SizedBox(height: Gap.xl),
                            Row(
                              children: [
                                Expanded(
                                    child: _Stat(
                                        label: 'First try', value: '$pct%', color: p.moss)),
                                const SizedBox(width: Gap.m),
                                Expanded(
                                    child: _Stat(
                                        label: 'Time',
                                        value: minutes < 1 ? '<1 min' : '${minutes.round()} min',
                                        color: p.sky)),
                                const SizedBox(width: Gap.m),
                                Expanded(
                                    child: _Stat(
                                        label: 'Skills saved',
                                        value: '$patterns',
                                        color: p.amber)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.m),
                  Text(
                    'Saved skills come back for a quick review just before you\'d forget them.',
                    style: context.text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Gap.l),
                  BigButton(label: 'Continue', onPressed: close),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stars pop in one after another.
class _AnimatedStars extends StatelessWidget {
  const _AnimatedStars(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '$count of 3 stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 500 + i * 250),
              curve: Interval(i * 0.25, 1, curve: Curves.elasticOut),
              builder: (_, v, _) => Transform.scale(
                scale: i < count ? v : 1,
                child: Icon(Icons.star_rounded, size: 48, color: i < count ? p.star : p.line),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: Gap.m, horizontal: Gap.s),
      borderColor: color.withValues(alpha: 0.4),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: context.text.labelSmall!.copyWith(color: color)),
          const SizedBox(height: Gap.xs),
          Text(value, style: context.text.headlineSmall),
        ],
      ),
    );
  }
}
