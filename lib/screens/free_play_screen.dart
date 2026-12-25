import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../music/theory.dart';
import '../widgets/piano_keyboard.dart';

/// Just a keyboard to play on, with a simple metronome.
class FreePlayScreen extends StatefulWidget {
  const FreePlayScreen({super.key});

  @override
  State<FreePlayScreen> createState() => _FreePlayScreenState();
}

class _FreePlayScreenState extends State<FreePlayScreen> {
  int _low = 48; // C3
  static const _span = 36; // three octaves, C3-C6
  late bool _labels = AppScope.read(context).progress.settings.showLabels;
  int? _lastNote;

  // Metronome
  Timer? _timer;
  int _bpm = 80;
  int _beatsPerBar = 4;
  int _beat = -1;

  final _opened = DateTime.now();
  late final _progress = AppScope.read(context).progress;

  @override
  void initState() {
    super.initState();
    _progress;
  }

  @override
  void dispose() {
    _timer?.cancel();
    final secs = DateTime.now().difference(_opened).inSeconds;
    // Count real playing time only (at most an hour per visit).
    if (secs >= 10) _progress.addPracticeSeconds(secs.clamp(0, 3600));
    super.dispose();
  }

  void _shift(int octaves) {
    setState(() => _low = (_low + 12 * octaves).clamp(24, 108 - _span));
  }

  void _toggleMetronome() {
    if (_timer != null) {
      _timer!.cancel();
      setState(() {
        _timer = null;
        _beat = -1;
      });
      return;
    }
    _beat = -1;
    _tick();
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(microseconds: 60000000 ~/ _bpm), (_) => _tick());
    setState(() {});
  }

  void _tick() {
    final audio = AppScope.read(context).audio;
    _beat = (_beat + 1) % _beatsPerBar;
    audio.click(accent: _beat == 0);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final high = _low + _span;
    final running = _timer != null;
    return Scaffold(
      backgroundColor: p.paper,
      appBar: AppBar(
        title: Text('Free play', style: context.text.titleLarge),
        actions: [
          IconButton(
            key: const Key('labels'),
            tooltip: _labels ? 'Hide note names' : 'Show note names',
            isSelected: _labels,
            icon: Icon(Icons.abc_rounded, color: _labels ? p.moss : p.inkSoft),
            onPressed: () => setState(() => _labels = !_labels),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Gap.l),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      children: [
                        Text(
                          _lastNote == null ? 'Play anything' : Pitch.fromMidi(_lastNote!).display,
                          style: context.text.displayMedium,
                        ),
                        const SizedBox(height: Gap.xs),
                        Text(
                          'Range ${Pitch.fromMidi(_low).display} to ${Pitch.fromMidi(high).display}',
                          style: context.text.bodySmall,
                        ),
                        const SizedBox(height: Gap.xl),
                        _metronome(p, running),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.l),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Octave down',
                    onPressed: _low > 24 ? () => _shift(-1) : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(width: Gap.m),
                  Text('Octave', style: context.text.labelLarge),
                  const SizedBox(width: Gap.m),
                  IconButton.filledTonal(
                    tooltip: 'Octave up',
                    onPressed: _low + _span < 108 ? () => _shift(1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.s),
            SizedBox(
              height: 200,
              width: double.infinity,
              child: PianoKeyboard(
                low: _low,
                high: high,
                labels: _labels,
                onDown: (m) => setState(() => _lastNote = m),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metronome(Palette p, bool running) {
    return Container(
      padding: const EdgeInsets.all(Gap.l),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Radii.m),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.av_timer_rounded, color: p.inkSoft),
              const SizedBox(width: Gap.s),
              Text('Metronome', style: context.text.titleMedium),
              const Spacer(),
              for (var i = 0; i < _beatsPerBar; i++)
                AnimatedContainer(
                  duration: Motion.fast,
                  margin: const EdgeInsets.only(left: 6),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _beat ? (i == 0 ? p.amber : p.moss) : p.line,
                  ),
                ),
            ],
          ),
          Row(
            children: [
              SizedBox(width: 72, child: Text('$_bpm bpm', style: context.text.labelLarge)),
              Expanded(
                child: Slider(
                  key: const Key('bpm'),
                  min: 40,
                  max: 200,
                  divisions: 160,
                  value: _bpm.toDouble(),
                  activeColor: p.moss,
                  label: '$_bpm',
                  onChanged: (v) {
                    setState(() => _bpm = v.round());
                    if (_timer != null) _restartTimer();
                  },
                ),
              ),
            ],
          ),
          Row(
            children: [
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                  ButtonSegment(value: 4, label: Text('4')),
                  ButtonSegment(value: 6, label: Text('6')),
                ],
                selected: {_beatsPerBar},
                onSelectionChanged: (v) => setState(() {
                  _beatsPerBar = v.first;
                  _beat = -1;
                }),
              ),
              const Spacer(),
              FilledButton.icon(
                key: const Key('metronome'),
                style: FilledButton.styleFrom(backgroundColor: running ? p.clay : p.moss),
                onPressed: _toggleMetronome,
                icon: Icon(running ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(running ? 'Stop' : 'Start'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
