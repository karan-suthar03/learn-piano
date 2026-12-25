import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../ui/widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget credit(String title, String body) => Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: Gap.xs),
                Text(body, style: context.text.bodyMedium!.copyWith(color: p.inkSoft)),
              ],
            ),
          ),
        );
    return Scaffold(
      backgroundColor: p.paper,
      appBar: AppBar(title: Text('About', style: context.text.titleLarge)),
      body: ListView(
        padding: const EdgeInsets.all(Gap.l),
        children: [
          Readable(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Learn Piano', style: context.text.displaySmall),
                const SizedBox(height: Gap.s),
                Text(
                  'A calm piano and music course, from your first note toward advanced playing. No account, no ads; your progress stays on this device.',
                  style: context.text.bodyLarge!.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: Gap.xl),
                credit('License', 'Free software under the GNU General Public License, version 3 (GPL-3.0).'),
                credit('Music font', 'Bravura by Steinberg Media Technologies, under the SIL Open Font License (OFL).'),
                credit('Piano', 'Piano: Salamander Grand Piano by Alexander Holm, CC-BY 3.0.'),
                credit('Sounds', 'Organ, bell and metronome sounds are synthesized for this app.'),
                credit('Spaced review', 'FSRS, the Free Spaced Repetition Scheduler, under the MIT license.'),
                credit('Type', 'Nunito and Fraunces, under the SIL Open Font License.'),
                const SizedBox(height: Gap.m),
                BigButton(
                  label: 'All open-source licenses',
                  outlined: true,
                  onPressed: () => showLicensePage(context: context, applicationName: 'Learn Piano'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
