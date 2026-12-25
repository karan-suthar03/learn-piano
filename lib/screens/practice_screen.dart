import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../lessons/model.dart';
import '../music/notation.dart';
import '../ui/widgets.dart';
import 'free_play_screen.dart';
import 'lesson_screen.dart';
import 'review_screen.dart';

/// A quick drill the learner can start any time.
class QuickDrill {
  const QuickDrill(this.id, this.title, this.subtitle, this.icon, this.drill, this.pool,
      {this.clef = Clef.treble, this.prompt = ''});
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String drill;
  final List<String> pool;
  final Clef clef;
  final String prompt;

  Exercise toExercise() => Exercise(
        id: 'practice-$id',
        type: ExerciseType.drill,
        prompt: prompt.isEmpty ? title : prompt,
        drill: drill,
        pool: pool,
        count: 10,
        clef: clef,
        lowKey: 48,
        highKey: 72,
      );
}

const quickDrills = [
  QuickDrill('treble', 'Treble notes', 'Name notes on the treble staff', Icons.music_note_rounded, 'name-note',
      ['C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4', 'C5', 'D5', 'E5', 'F5', 'G5'],
      prompt: 'Name each note.'),
  QuickDrill('bass', 'Bass notes', 'Name notes on the bass staff', Icons.music_note_outlined, 'name-note',
      ['F2', 'G2', 'A2', 'B2', 'C3', 'D3', 'E3', 'F3', 'G3', 'A3', 'B3', 'C4'],
      clef: Clef.bass, prompt: 'Name each note.'),
  QuickDrill('keys', 'Find the key', 'Tap the key for each letter', Icons.piano_rounded, 'find-key',
      ['C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4', 'F#4', 'Bb4', 'C#4', 'Eb4', 'Ab4'],
      prompt: 'Find each key.'),
  QuickDrill('intervals', 'Interval ear', 'Hear two notes, name the gap', Icons.hearing_rounded, 'interval-ear',
      ['M2', 'M3', 'P4', 'P5', 'M6', 'P8'],
      prompt: 'Listen, then name the interval.'),
  QuickDrill('chords', 'Chord ear', 'Major, minor and more by ear', Icons.graphic_eq_rounded, 'chord-ear',
      ['major', 'minor', 'diminished', 'augmented'],
      prompt: 'Listen, then name the chord.'),
];

void startDrill(BuildContext context, QuickDrill d) {
  final e = d.toExercise();
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => LessonScreen(
      lesson: Lesson(id: e.id, title: d.title, goal: d.subtitle, exercises: [e]),
      exercises: [e],
      title: d.title,
      isReview: true,
    ),
  ));
}

class PracticeTab extends StatelessWidget {
  const PracticeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final due = context.app.progress.duePatterns().length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Gap.l),
        children: [
          Readable(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.s, Gap.s, Gap.s, Gap.l),
                  child: Text('Practice', style: context.text.displaySmall),
                ),
                Panel(
                  padding: const EdgeInsets.all(Gap.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.replay_rounded, color: p.sky, size: 32),
                          const SizedBox(width: Gap.m),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Review', style: context.text.headlineSmall),
                                Text(
                                  due == 0
                                      ? 'Nothing due. Ideas come back here when it\'s time.'
                                      : '$due idea${due == 1 ? '' : 's'} due for a quick look',
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Gap.l),
                      BigButton(
                        key: const Key('start-review'),
                        label: due == 0 ? 'All caught up' : 'Review $due',
                        color: p.sky,
                        onPressed: due == 0 ? null : () => startReview(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Gap.xl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                  child: Text('QUICK DRILLS', style: context.text.labelMedium!.copyWith(color: p.moss)),
                ),
                const SizedBox(height: Gap.s),
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth > 520 ? 2 : 1;
                  final w = (c.maxWidth - (cols - 1) * Gap.m) / cols;
                  return Wrap(
                    spacing: Gap.m,
                    runSpacing: Gap.m,
                    children: [
                      for (final d in quickDrills)
                        SizedBox(
                          width: w,
                          child: Panel(
                            key: Key('drill-${d.id}'),
                            onTap: () => startDrill(context, d),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: p.amberSoft,
                                    borderRadius: BorderRadius.circular(Radii.s),
                                  ),
                                  child: Icon(d.icon, color: p.amber),
                                ),
                                const SizedBox(width: Gap.m),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(d.title, style: context.text.titleMedium),
                                      Text(d.subtitle, style: context.text.bodySmall),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded, color: p.inkFaint),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: Gap.xl),
                Panel(
                  key: const Key('free-play'),
                  color: p.mossSoft,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const FreePlayScreen())),
                  child: Row(
                    children: [
                      Icon(Icons.piano_rounded, color: p.moss, size: 32),
                      const SizedBox(width: Gap.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Free play', style: context.text.titleLarge),
                            Text('A full keyboard and a metronome, just for playing',
                                style: context.text.bodySmall),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.moss),
                    ],
                  ),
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
