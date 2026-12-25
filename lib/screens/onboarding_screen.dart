import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';

/// A short, calm welcome: what the learner plays on and how much time they
/// have, then home.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  Instrument? _instrument;
  int _minutes = 10;

  void _finish() {
    final progress = context.app.progress;
    progress.settings
      ..dailyMinutes = _minutes
      ..instrument = _instrument ?? Instrument.none;
    progress.finishOnboarding();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        child: Readable(
          child: Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: AnimatedSwitcher(
              duration: Motion.slow,
              child: KeyedSubtree(
                key: ValueKey(_page),
                child: switch (_page) {
                  0 => _welcome(),
                  1 => _instrumentPage(),
                  _ => _time(),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _step({required List<Widget> children, required Widget button}) => Column(
        children: [
          Expanded(
            child: Center(child: SingleChildScrollView(child: Column(children: children))),
          ),
          const SizedBox(height: Gap.m),
          button,
        ],
      );

  Widget _choice({
    required bool selected,
    required String title,
    String? sub,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: Panel(
        borderColor: selected ? p.moss : null,
        color: selected ? p.mossSoft : null,
        onTap: onTap,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: selected ? p.moss : p.inkSoft),
              const SizedBox(width: Gap.m),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  if (sub != null) Text(sub, style: context.text.bodySmall),
                ],
              ),
            ),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? p.moss : p.inkFaint),
          ],
        ),
      ),
    );
  }

  Widget _welcome() {
    final p = context.palette;
    return _step(
      children: [
        const _MiniKeys(),
        const SizedBox(height: Gap.xxl),
        Text('Learn piano, calmly', style: context.text.displayMedium, textAlign: TextAlign.center),
        const SizedBox(height: Gap.m),
        Text(
          'From what music is and why it moves us, to reading, chords and real pieces. Short lessons, a keyboard on screen, and reviews so nothing slips away.',
          style: context.text.bodyLarge!.copyWith(color: p.inkSoft),
          textAlign: TextAlign.center,
        ),
      ],
      button: BigButton(label: 'Get started', onPressed: () => setState(() => _page = 1)),
    );
  }

  Widget _instrumentPage() {
    return _step(
      children: [
        const CoachSays('Do you have a piano or keyboard at home?',
            secondary: 'No problem if not: every lesson works on the keyboard on screen.'),
        const SizedBox(height: Gap.xl),
        for (final (i, title, sub, icon) in const [
          (Instrument.none, 'Not yet', 'I\'ll use the on-screen keyboard.', Icons.touch_app_rounded),
          (Instrument.digital, 'A digital keyboard', 'Or a digital piano.', Icons.piano_rounded),
          (Instrument.acoustic, 'An acoustic piano', 'Upright or grand.', Icons.music_note_rounded),
        ])
          _choice(
            selected: _instrument == i,
            title: title,
            sub: sub,
            icon: icon,
            onTap: () => setState(() => _instrument = i),
          ),
      ],
      button: BigButton(
        label: 'Continue',
        onPressed: _instrument == null ? null : () => setState(() => _page = 2),
      ),
    );
  }

  Widget _time() {
    return _step(
      children: [
        const CoachSays('How much time would you like to spend on a normal day?',
            secondary: 'Small and steady beats long and rare. You can change this any time.'),
        const SizedBox(height: Gap.xl),
        for (final m in const [5, 10, 15, 20])
          _choice(
            selected: _minutes == m,
            title: '$m minutes',
            sub: switch (m) { 5 => 'Light', 10 => 'Steady', 15 => 'Keen', _ => 'Serious' },
            onTap: () => setState(() => _minutes = m),
          ),
      ],
      button: BigButton(label: 'Start learning', onPressed: _finish),
    );
  }
}

/// A little decorative octave.
class _MiniKeys extends StatelessWidget {
  const _MiniKeys();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const w = 30.0, h = 110.0;
    return SizedBox(
      width: w * 7,
      height: h,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(
                    color: i == 0 ? p.mossSoft : p.surfaceRaised,
                    border: Border.all(color: p.line),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                  ),
                ),
            ],
          ),
          for (final i in const [0, 1, 3, 4, 5])
            Positioned(
              left: w * (i + 1) - w * 0.3,
              child: Container(
                width: w * 0.6,
                height: h * 0.6,
                decoration: BoxDecoration(
                  color: p.ink,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
