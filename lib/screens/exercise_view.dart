import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/audio.dart';
import '../app/theme.dart';
import '../lessons/drills.dart';
import '../lessons/model.dart';
import '../lessons/rhythm_judge.dart';
import '../music/notation.dart';
import '../ui/widgets.dart';
import '../widgets/piano_keyboard.dart';
import '../widgets/staff_view.dart';

/// How one exercise went, for spaced review.
class ExerciseOutcome {
  const ExerciseOutcome({required this.mistakes, required this.usedHint});
  final int mistakes;
  final bool usedHint;
  bool get firstTry => mistakes == 0 && !usedHint;
}

/// Plays one exercise of any type. Calls [onDone] once, when the learner
/// presses Continue after solving it (or after reading a `show` card).
class ExerciseView extends StatefulWidget {
  const ExerciseView({
    required this.exercise,
    required this.onDone,
    this.onOutcome,
    this.audio,
    this.drillSeed,
    super.key,
  });

  final Exercise exercise;
  final void Function(bool firstTry) onDone;

  /// Called just before [onDone] with the details.
  final void Function(ExerciseOutcome outcome)? onOutcome;

  /// Defaults to the app's audio, or [PianoAudio.instance].
  final PianoAudio? audio;

  /// Fixes the drill items (tests).
  final int? drillSeed;

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

enum _RhythmPhase { idle, countIn, running, judged }

class _ExerciseViewState extends State<ExerciseView> {
  Exercise get e => widget.exercise;
  late PianoAudio _audio;

  // Shared state.
  int _mistakes = 0;
  int _hintsShown = 0;
  bool _solved = false;
  bool _done = false;
  String? _wrongText;
  Map<int, Color> _flash = const {};
  Timer? _flashTimer;
  bool _playing = false;
  int? _playCursor;

  // sequence
  int _step = 0;
  final Map<int, DateTime> _chordTaps = {};
  final Set<int> _held = {};
  final List<double> _stepTimes = [];
  final Stopwatch _seqClock = Stopwatch();
  String? _tempoNote;

  // choice
  final Set<int> _wrongChoices = {};

  // rhythm
  _RhythmPhase _rPhase = _RhythmPhase.idle;
  final Stopwatch _clock = Stopwatch();
  double _t0 = 0;
  final List<double> _taps = [];
  final List<Timer> _rTimers = [];
  int _beatShown = 0;
  RhythmResult? _rResult;
  bool _padDown = false;

  // drill
  List<DrillItem> _items = const [];
  int _di = 0;
  int _drillFirst = 0;
  bool _itemWrong = false;
  bool _itemDone = false;
  final Set<int> _itemWrongChoices = {};
  Timer? _drillTimer;

  @override
  void initState() {
    super.initState();
    if (e.type == ExerciseType.drill) {
      _items = generateDrill(
        drill: e.drill ?? 'name-note',
        pool: e.pool,
        count: e.count,
        clef: e.clef,
        seed: widget.drillSeed ?? Random().nextInt(1 << 30),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (e.type == ExerciseType.choice && e.play.isNotEmpty) _listen(e.play);
      if (e.type == ExerciseType.degree) _listen(e.degreePlay);
      if (e.type == ExerciseType.drill) _autoPlayItem();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = widget.audio ??
        context.getInheritedWidgetOfExactType<AppScope>()?.audio ??
        PianoAudio.instance;
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _drillTimer?.cancel();
    for (final t in _rTimers) {
      t.cancel();
    }
    if (_playing) _audio.stopPlayback();
    super.dispose();
  }

  bool get _labels {
    final s = context.getInheritedWidgetOfExactType<AppScope>()?.progress.settings;
    return e.labels || (s?.showLabels ?? false);
  }

  // Shared helpers ------------------------------------------------------------

  void _flashKeys(Map<int, Color> f, {int ms = 450}) {
    _flashTimer?.cancel();
    setState(() => _flash = f);
    _flashTimer = Timer(Duration(milliseconds: ms), () {
      if (mounted) setState(() => _flash = const {});
    });
  }

  void _wrong(String text) {
    _audio.sfx(Sfx.wrong);
    setState(() {
      _mistakes++;
      _wrongText = text;
    });
  }

  void _solve() {
    _audio.sfx(Sfx.correct);
    setState(() {
      _solved = true;
      _wrongText = null;
    });
  }

  void _finish() {
    if (_done) return;
    if (!_solved && e.type != ExerciseType.show) return;
    _done = true;
    final outcome = ExerciseOutcome(mistakes: _mistakes, usedHint: _hintsShown > 0);
    widget.onOutcome?.call(outcome);
    widget.onDone(e.type == ExerciseType.drill ? _drillPassed : outcome.firstTry);
  }

  bool get _canHint => !_solved && _hintsShown < e.hints.length;

  void _hint() {
    if (!_canHint) return;
    setState(() => _hintsShown++);
  }

  Future<void> _listen(List<StaffEvent> events) async {
    if (events.isEmpty) return;
    if (_playing) {
      _audio.stopPlayback();
    }
    setState(() => _playing = true);
    await _audio.init();
    final pl = playList(events, instrument: e.instrument);
    await _audio.playEvents(pl.events, bpm: e.bpm, onEvent: (i) {
      if (mounted) setState(() => _playCursor = i < pl.index.length ? pl.index[i] : null);
    });
    if (mounted) {
      setState(() {
        _playing = false;
        _playCursor = null;
      });
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent ev) {
    if (ev is! KeyDownEvent) return KeyEventResult.ignored;
    final k = ev.logicalKey;
    final isSpace = k == LogicalKeyboardKey.space;
    final isEnter = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter;
    if (e.type == ExerciseType.rhythm && isSpace && !_solved) {
      if (_rPhase == _RhythmPhase.idle || _rPhase == _RhythmPhase.judged) {
        _startRhythm();
      } else {
        _tap();
      }
      return KeyEventResult.handled;
    }
    if (isSpace || isEnter) {
      if (_solved || e.type == ExerciseType.show) {
        _finish();
        return KeyEventResult.handled;
      }
      if (e.type == ExerciseType.rhythm) {
        _startRhythm();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (k == LogicalKeyboardKey.keyH) {
      _hint();
      return KeyEventResult.handled;
    }
    final digit = _digit(k);
    if (digit != null) {
      if ((e.type == ExerciseType.choice || e.degreeByChoice) && digit <= e.options.length) {
        _pickChoice(digit - 1);
        return KeyEventResult.handled;
      }
      if (e.type == ExerciseType.drill && _di < _items.length && _items[_di].isChoice &&
          digit <= _items[_di].options.length) {
        _pickDrillChoice(digit - 1);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  static int? _digit(LogicalKeyboardKey k) {
    const top = [
      LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4, LogicalKeyboardKey.digit5, LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7, LogicalKeyboardKey.digit8, LogicalKeyboardKey.digit9,
    ];
    const pad = [
      LogicalKeyboardKey.numpad1, LogicalKeyboardKey.numpad2, LogicalKeyboardKey.numpad3,
      LogicalKeyboardKey.numpad4, LogicalKeyboardKey.numpad5, LogicalKeyboardKey.numpad6,
      LogicalKeyboardKey.numpad7, LogicalKeyboardKey.numpad8, LogicalKeyboardKey.numpad9,
    ];
    var i = top.indexOf(k);
    if (i < 0) i = pad.indexOf(k);
    return i < 0 ? null : i + 1;
  }

  // key ------------------------------------------------------------------------

  void _keyDown(int midi) {
    if (_solved) return;
    final p = context.palette;
    if (e.answer.isNotEmpty && e.answer.first.any((a) => e.matches(midi, a))) {
      _flashKeys({midi: p.moss}, ms: 900);
      _solve();
      return;
    }
    _flashKeys({midi: p.clay});
    final sameClass = e.answer.isNotEmpty &&
        e.answer.first.any((a) => a.midi % 12 == midi % 12);
    _wrong(sameClass
        ? 'Right note name, but a different one. Look again at where it sits.'
        : 'Not that one. Have another look.');
  }

  // sequence -------------------------------------------------------------------

  /// Staff event index for each answer step (non-rest events in order;
  /// a note tied from the one before is held, not a new step).
  List<int> get _stepEvents {
    final s = e.staff;
    if (s == null) return const [];
    return [
      for (final o in expectedOnsets(s.events, e.bpm)) o.eventIndex,
    ];
  }

  /// Tempo mode: compare the step times with the staff rhythm at [bpm].
  void _judgeSequenceTempo() {
    final s = e.staff;
    if (!e.tempoMode || s == null) return;
    final expected = expectedOnsets(s.events, e.bpm);
    if (expected.length != _stepTimes.length) return;
    final r = judgeTempo(expected, _stepTimes, tolerance: max(e.tolerance, 200));
    if (r.passed) {
      _tempoNote = 'Right notes, steady in time.';
    } else {
      _mistakes++;
      final off = r.verdicts.where((v) => v != TapVerdict.hit).length;
      _tempoNote = 'Right notes. $off came a little out of time; try counting along.';
    }
  }

  void _seqDown(int midi) {
    _held.add(midi);
    if (_solved || _step >= e.answer.length) return;
    final p = context.palette;
    final want = e.answer[_step];
    final match = want.indexWhere((a) => e.matches(midi, a));
    if (match < 0) {
      _chordTaps.clear();
      _flashKeys({midi: p.clay});
      _wrong(want.length > 1
          ? 'Not part of this chord. Start the chord again.'
          : 'Not quite. Try that note again.');
      return;
    }
    if (want.length > 1) {
      final now = DateTime.now();
      _chordTaps[match] = now;
      // Keys still held count; tapped keys count for a short window.
      _chordTaps.removeWhere((i, t) =>
          now.difference(t) > const Duration(milliseconds: 1500) &&
          !_held.any((h) => e.matches(h, want[i])));
      if (_chordTaps.length < want.length) {
        setState(() => _wrongText = null);
        return;
      }
      _chordTaps.clear();
    }
    _flashKeys({midi: p.moss}, ms: 300);
    if (!_seqClock.isRunning) _seqClock.start();
    _stepTimes.add(_seqClock.elapsedMicroseconds / 1000);
    setState(() {
      _step++;
      _wrongText = null;
    });
    if (_step >= e.answer.length) {
      _judgeSequenceTempo();
      _solve();
    }
  }

  void _keyUp(int midi) => _held.remove(midi);

  // degree ---------------------------------------------------------------------

  void _degreeKey(int midi) {
    if (_solved) return;
    final p = context.palette;
    if (e.answer.isNotEmpty && e.answer.first.any((a) => e.matches(midi, a))) {
      _flashKeys({midi: p.moss}, ms: 900);
      _solve();
      return;
    }
    _flashKeys({midi: p.clay});
    _wrong('Not that one. Listen to the home note, then compare.');
  }

  // choice ---------------------------------------------------------------------

  void _pickChoice(int i) {
    if (_solved || _wrongChoices.contains(i)) return;
    if (i == e.answerIndex) {
      _solve();
    } else {
      setState(() => _wrongChoices.add(i));
      _wrong('Not that one. Listen or look once more.');
    }
  }

  // rhythm ---------------------------------------------------------------------

  List<StaffEvent> get _rEvents => e.staff?.events ?? const [];

  void _cancelRhythmTimers() {
    for (final t in _rTimers) {
      t.cancel();
    }
    _rTimers.clear();
  }

  void _startRhythm() {
    if (_solved) return;
    _cancelRhythmTimers();
    _audio.init();
    final beat = beatMs(e.bpm);
    final count = countInBeats(e.staff?.time, e.countIn);
    final length = rhythmLengthMs(_rEvents, e.bpm);
    final perBar = (e.staff?.beatsPerBar ?? 4).round().clamp(1, 12);
    _taps.clear();
    _t0 = count * beat;
    _clock
      ..reset()
      ..start();
    setState(() {
      _rPhase = _RhythmPhase.countIn;
      _rResult = null;
      _beatShown = 0;
      _wrongText = null;
    });
    final totalBeats = count + (length / beat).ceil();
    for (var b = 0; b < totalBeats; b++) {
      _rTimers.add(Timer(Duration(milliseconds: (b * beat).round()), () {
        if (!mounted) return;
        final inRhythm = b - count;
        _audio.click(accent: inRhythm < 0 ? b == 0 : inRhythm % perBar == 0);
        setState(() {
          _beatShown = b - count;
          if (b >= count) _rPhase = _RhythmPhase.running;
        });
      }));
    }
    _rTimers.add(Timer(
        Duration(milliseconds: (_t0 + length + e.tolerance * 2).round()), _judgeRhythm));
  }

  void _tap() {
    if (_rPhase != _RhythmPhase.countIn && _rPhase != _RhythmPhase.running) return;
    _taps.add(_clock.elapsedMicroseconds / 1000 - _t0);
    setState(() => _padDown = true);
    Timer(const Duration(milliseconds: 90), () {
      if (mounted) setState(() => _padDown = false);
    });
  }

  void _judgeRhythm() {
    if (!mounted) return;
    _clock.stop();
    final r = judgeTaps(expectedOnsets(_rEvents, e.bpm), _taps, tolerance: e.tolerance);
    setState(() {
      _rPhase = _RhythmPhase.judged;
      _rResult = r;
    });
    if (r.passed) {
      _solve();
    } else {
      final early = r.verdicts.where((v) => v == TapVerdict.early).length;
      final late = r.verdicts.where((v) => v == TapVerdict.late).length;
      final missed = r.verdicts.where((v) => v == TapVerdict.missed).length;
      final parts = [
        '${r.hits} of ${r.verdicts.length} in time.',
        if (early > 0) 'A little early on $early.',
        if (late > 0) 'A little late on $late.',
        if (missed > 0) '$missed missed.',
        if (r.extraTaps > 0) '${r.extraTaps} extra tap${r.extraTaps == 1 ? '' : 's'}.',
      ];
      _wrong(parts.join(' '));
    }
  }

  Map<int, Color> _rhythmColors(Palette p) {
    final r = _rResult;
    if (r == null) return const {};
    final on = expectedOnsets(_rEvents, e.bpm);
    return {
      for (var i = 0; i < on.length; i++)
        on[i].eventIndex: switch (r.verdicts[i]) {
          TapVerdict.hit => p.moss,
          TapVerdict.early || TapVerdict.late => p.amber,
          TapVerdict.missed => p.clay,
        }
    };
  }

  // drill ----------------------------------------------------------------------

  bool get _drillPassed =>
      _hintsShown == 0 && _items.isNotEmpty && _drillFirst / _items.length >= 0.8;

  void _autoPlayItem() {
    if (_di < _items.length && _items[_di].play.isNotEmpty) _listen(_items[_di].play);
  }

  void _drillRight() {
    _audio.sfx(Sfx.correct);
    setState(() {
      _itemDone = true;
      if (!_itemWrong) _drillFirst++;
    });
    _drillTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      setState(() {
        _di++;
        _itemDone = false;
        _itemWrong = false;
        _itemWrongChoices.clear();
        _wrongText = null;
      });
      if (_di >= _items.length) {
        _solve();
      } else {
        _autoPlayItem();
      }
    });
  }

  void _drillWrong() {
    _audio.sfx(Sfx.wrong);
    setState(() {
      if (!_itemWrong) _mistakes++;
      _itemWrong = true;
      _wrongText = 'Not that one.';
    });
  }

  void _pickDrillChoice(int i) {
    if (_itemDone || _solved || _itemWrongChoices.contains(i)) return;
    final it = _items[_di];
    if (i == it.answerIndex) {
      _drillRight();
    } else {
      setState(() => _itemWrongChoices.add(i));
      _drillWrong();
    }
  }

  void _drillKey(int midi) {
    if (_itemDone || _solved || _di >= _items.length) return;
    final t = _items[_di].target!;
    final p = context.palette;
    if (midi % 12 == t.midi % 12) {
      _flashKeys({midi: p.moss});
      _drillRight();
    } else {
      _flashKeys({midi: p.clay});
      _drillWrong();
    }
  }

  // Build ----------------------------------------------------------------------

  (String, IconData, Color) _look(Palette p) => switch (e.type) {
        ExerciseType.show => ('Take a look', Icons.menu_book_rounded, p.inkSoft),
        ExerciseType.key => ('Find the key', Icons.touch_app_rounded, p.sky),
        ExerciseType.sequence => ('Play it', Icons.piano_rounded, p.moss),
        ExerciseType.choice => e.play.isNotEmpty
            ? ('Listen and choose', Icons.hearing_rounded, p.rose)
            : ('Pick an answer', Icons.help_rounded, p.plum),
        ExerciseType.rhythm => ('Tap the rhythm', Icons.av_timer_rounded, p.amber),
        ExerciseType.drill => ('Quick drill', Icons.bolt_rounded, p.teal),
        ExerciseType.degree => ('Hear the degree', Icons.hearing_rounded, p.rose),
      };

  Widget? _bannerTrailing(Palette p, Color c) {
    final style = context.text.titleSmall!.copyWith(color: c);
    switch (e.type) {
      case ExerciseType.sequence when e.answer.length > 1:
        return Text('${min(_step, e.answer.length)} / ${e.answer.length}', style: style);
      case ExerciseType.drill:
        return Text('${min(_di + (_itemDone ? 1 : 0), _items.length)} / ${_items.length}',
            style: style);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (label, icon, color) = _look(p);
    final keyboard = _keyboard(p);
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, Gap.l),
              child: Readable(
                maxWidth: 640,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TaskBanner(
                        label: label,
                        icon: icon,
                        color: color,
                        trailing: _bannerTrailing(p, color)),
                    const SizedBox(height: Gap.l),
                    Text(e.prompt, style: context.text.headlineSmall),
                    const SizedBox(height: Gap.l),
                    ..._body(p),
                    if (_hintsShown > 0) ...[
                      const SizedBox(height: Gap.m),
                      for (final h in e.hints.take(_hintsShown))
                        Padding(
                          padding: const EdgeInsets.only(bottom: Gap.s),
                          child: Panel(
                            color: p.amberSoft,
                            borderColor: p.amber.withValues(alpha: 0.4),
                            padding: const EdgeInsets.all(Gap.m),
                            child: Row(
                              children: [
                                Icon(Icons.lightbulb_outline_rounded, color: p.amber),
                                const SizedBox(width: Gap.s),
                                Expanded(child: Text(h, style: context.text.bodyLarge)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (keyboard != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.s),
              child: keyboard,
            ),
          _footer(p),
        ],
      ),
    );
  }

  Widget? _keyboard(Palette p) {
    final drillKeys = e.type == ExerciseType.drill &&
        _items.isNotEmpty &&
        _items.first.kind == DrillKind.findKey;
    final show = switch (e.type) {
      ExerciseType.key || ExerciseType.sequence => true,
      ExerciseType.show => e.marks.isNotEmpty || e.staff == null,
      ExerciseType.drill => drillKeys,
      ExerciseType.degree => !e.degreeByChoice,
      _ => false,
    };
    if (!show) return null;
    void Function(int)? down = switch (e.type) {
      ExerciseType.key => _keyDown,
      ExerciseType.sequence => _seqDown,
      ExerciseType.drill => _drillKey,
      ExerciseType.degree => _degreeKey,
      _ => null,
    };
    return PianoKeyboard(
      low: e.lowKey,
      high: e.highKey,
      marks: e.marks,
      flash: _flash,
      labels: _labels,
      onDown: down,
      onUp: _keyUp,
    );
  }

  List<Widget> _body(Palette p) {
    final out = <Widget>[];
    final staff = e.staff;
    Widget listen(List<StaffEvent> ev, {String label = 'Listen'}) => Center(
          child: ListenButton(
            playing: _playing,
            label: _playing ? 'Playing' : label,
            onPressed: () => _listen(ev),
          ),
        );
    switch (e.type) {
      case ExerciseType.show:
      case ExerciseType.key:
        if (staff != null) {
          out.add(StaffView(
            staff: staff,
            letterNames: e.labels,
            cursor: _playCursor != null && e.play.length == staff.events.length
                ? _playCursor
                : null,
          ));
          out.add(const SizedBox(height: Gap.m));
        }
        if (e.play.isNotEmpty) out.add(listen(e.play));
        if (e.explain != null && e.type == ExerciseType.show) {
          out.add(const SizedBox(height: Gap.m));
          out.add(Text(e.explain!,
              style: context.text.bodyLarge!.copyWith(color: p.inkSoft)));
        }
      case ExerciseType.sequence:
        if (staff != null) {
          final steps = _stepEvents;
          final colors = <int, Color>{
            for (var i = 0; i < min(_step, steps.length); i++) steps[i]: p.moss,
          };
          out.add(StaffView(
            staff: staff,
            letterNames: e.labels,
            eventColors: colors,
            cursor: _playCursor ??
                (!_solved && _step < steps.length ? steps[_step] : null),
          ));
          out.add(const SizedBox(height: Gap.m));
        }
        final hear = e.play.isNotEmpty ? e.play : (staff?.events ?? const <StaffEvent>[]);
        if (hear.isNotEmpty) out.add(listen(hear));
        if (!_solved && _step < e.answer.length && e.answer[_step].length > 1) {
          out.add(const SizedBox(height: Gap.s));
          out.add(Center(
            child: Pill('Chord: ${_chordTaps.length} of ${e.answer[_step].length} keys',
                color: p.moss, icon: Icons.piano_rounded),
          ));
        }
      case ExerciseType.choice:
        if (staff != null) {
          out.add(StaffView(staff: staff, letterNames: e.labels));
          out.add(const SizedBox(height: Gap.m));
        }
        if (e.play.isNotEmpty) {
          out.add(listen(e.play, label: 'Listen again'));
          out.add(const SizedBox(height: Gap.l));
        }
        out.addAll(_choiceButtons(p));
      case ExerciseType.degree:
        out.add(Center(
          child: Wrap(
            spacing: Gap.m,
            runSpacing: Gap.s,
            alignment: WrapAlignment.center,
            children: [
              ListenButton(
                playing: _playing,
                label: _playing ? 'Playing' : 'Key and note',
                onPressed: () => _listen(e.degreePlay),
              ),
              if (e.play.isNotEmpty)
                ListenButton(
                  playing: _playing,
                  label: 'Just the note',
                  onPressed: () => _listen(e.play),
                ),
            ],
          ),
        ));
        out.add(const SizedBox(height: Gap.l));
        if (e.degreeByChoice) out.addAll(_choiceButtons(p));
      case ExerciseType.rhythm:
        out.addAll(_rhythmBody(p));
      case ExerciseType.drill:
        out.addAll(_drillBody(p));
    }
    return out;
  }

  List<Widget> _choiceButtons(Palette p) => [
        for (var i = 0; i < e.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.s),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceButton(
                    label: e.options[i],
                    number: e.options.length <= 9 ? i + 1 : null,
                    state: _solved
                        ? (i == e.answerIndex ? ChoiceState.right : ChoiceState.dimmed)
                        : _wrongChoices.contains(i)
                            ? ChoiceState.wrong
                            : ChoiceState.idle,
                    onTap: _solved ? null : () => _pickChoice(i),
                  ),
                ),
                if (i < e.optionPlay.length && e.optionPlay[i].isNotEmpty) ...[
                  const SizedBox(width: Gap.s),
                  IconButton(
                    key: ValueKey('option-play-$i'),
                    tooltip: 'Hear ${e.options[i]}',
                    color: p.sky,
                    icon: const Icon(Icons.volume_up_rounded),
                    onPressed: () => _listen(e.optionPlay[i]),
                  ),
                ],
              ],
            ),
          ),
      ];

  List<Widget> _rhythmBody(Palette p) {
    final staff = e.staff;
    final r = _rResult;
    final active = _rPhase == _RhythmPhase.countIn || _rPhase == _RhythmPhase.running;
    final count = countInBeats(e.staff?.time, e.countIn);
    final status = switch (_rPhase) {
      _RhythmPhase.idle => 'Press Start, listen to $count clicks, then tap.',
      _RhythmPhase.countIn => 'Count in: ${count + _beatShown + 1}',
      _RhythmPhase.running => 'Tap',
      _RhythmPhase.judged => r == null ? '' : '${r.hits} of ${r.verdicts.length} in time',
    };
    return [
      if (staff != null) ...[
        StaffView(staff: staff, eventColors: _rhythmColors(p), cursor: _playCursor),
        const SizedBox(height: Gap.s),
      ],
      if (r != null) _verdictRow(p, r),
      const SizedBox(height: Gap.m),
      Center(
        child: Wrap(
          spacing: Gap.m,
          runSpacing: Gap.s,
          alignment: WrapAlignment.center,
          children: [
            ListenButton(
              playing: _playing,
              onPressed: active ? null : () => _listen(_rEvents),
            ),
            if (!_solved)
              OutlinedButton.icon(
                onPressed: active ? null : _startRhythm,
                icon: Icon(r == null ? Icons.play_arrow_rounded : Icons.replay_rounded),
                label: Text(r == null ? 'Start' : 'Retry'),
              ),
          ],
        ),
      ),
      const SizedBox(height: Gap.m),
      Center(child: Text(status, style: context.text.titleMedium!.copyWith(color: p.inkSoft))),
      const SizedBox(height: Gap.m),
      Semantics(
        button: true,
        label: 'Tap pad',
        child: Listener(
          onPointerDown: (_) => _tap(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            height: 150,
            decoration: BoxDecoration(
              color: _padDown
                  ? p.amber.withValues(alpha: 0.35)
                  : active
                      ? p.amberSoft
                      : p.surface,
              borderRadius: BorderRadius.circular(Radii.l),
              border: Border.all(color: active ? p.amber : p.line, width: 2),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app_rounded, size: 40, color: active ? p.amber : p.inkFaint),
                const SizedBox(height: Gap.xs),
                Text('Tap here or press Space', style: context.text.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _verdictRow(Palette p, RhythmResult r) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Gap.xs,
      runSpacing: Gap.xs,
      children: [
        for (var i = 0; i < r.verdicts.length; i++)
          switch (r.verdicts[i]) {
            TapVerdict.hit => Pill('${i + 1} ok', color: p.moss),
            TapVerdict.early => Pill('${i + 1} early', color: p.amber),
            TapVerdict.late => Pill('${i + 1} late', color: p.amber),
            TapVerdict.missed => Pill('${i + 1} missed', color: p.clay),
          },
      ],
    );
  }

  List<Widget> _drillBody(Palette p) {
    if (_di >= _items.length) {
      return [
        Center(
          child: Text('$_drillFirst of ${_items.length} right first time',
              style: context.text.titleLarge),
        ),
      ];
    }
    final it = _items[_di];
    final out = <Widget>[
      SoftProgress(value: (_di + (_itemDone ? 1 : 0)) / _items.length, color: p.teal, height: 8),
      const SizedBox(height: Gap.l),
      Text(it.prompt, style: context.text.titleMedium!.copyWith(color: p.inkSoft)),
      const SizedBox(height: Gap.m),
    ];
    if (it.staff != null) {
      out.add(StaffView(staff: it.staff!));
      out.add(const SizedBox(height: Gap.m));
    }
    if (it.kind == DrillKind.findKey) {
      out.add(Center(
        child: Text(it.target!.display,
            style: context.text.displayMedium!.copyWith(color: _itemDone ? p.moss : p.ink)),
      ));
    }
    if (it.play.isNotEmpty) {
      out.add(Center(
        child: ListenButton(
            playing: _playing, label: 'Listen again', onPressed: () => _listen(it.play)),
      ));
      out.add(const SizedBox(height: Gap.l));
    }
    if (it.isChoice) {
      for (var i = 0; i < it.options.length; i++) {
        out.add(Padding(
          padding: const EdgeInsets.only(bottom: Gap.s),
          child: ChoiceButton(
            key: ValueKey('drill-$_di-$i'),
            label: it.options[i],
            number: i + 1,
            state: _itemDone
                ? (i == it.answerIndex ? ChoiceState.right : ChoiceState.dimmed)
                : _itemWrongChoices.contains(i)
                    ? ChoiceState.wrong
                    : ChoiceState.idle,
            onTap: _itemDone ? null : () => _pickDrillChoice(i),
          ),
        ));
      }
    }
    return out;
  }

  Widget _footer(Palette p) {
    Widget content;
    var bg = p.paper;
    if (e.type == ExerciseType.show) {
      content = BigButton(label: 'Continue', onPressed: _finish);
    } else if (_solved) {
      bg = p.mossSoft;
      final drill = e.type == ExerciseType.drill;
      final title = drill
          ? (_drillPassed ? 'Well done' : 'Drill done')
          : _mistakes == 0 && _hintsShown == 0
              ? 'Exactly right'
              : 'You got it';
      final text = drill
          ? [
              '$_drillFirst of ${_items.length} right first time.',
              ?e.explain,
            ].join(' ')
          : [?_tempoNote, ?e.explain].join(' ');
      content = Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: p.moss, size: 26),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: Text(title,
                      style: context.text.headlineSmall!.copyWith(color: p.moss)),
                ),
              ],
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: Gap.s),
              Text(text, style: context.text.bodyLarge),
            ],
            const SizedBox(height: Gap.l),
            BigButton(label: 'Continue', onPressed: _finish),
          ],
        ),
      );
    } else {
      final wrong = _wrongText;
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: Motion.medium,
            child: wrong == null
                ? const SizedBox.shrink()
                : Semantics(
                    key: ValueKey(wrong + _mistakes.toString()),
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(Gap.m),
                      margin: const EdgeInsets.only(bottom: Gap.s),
                      decoration: BoxDecoration(
                        color: p.claySoft,
                        borderRadius: BorderRadius.circular(Radii.m),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_rounded, color: p.clay),
                          const SizedBox(width: Gap.s),
                          Expanded(child: Text(wrong, style: context.text.bodyLarge)),
                        ],
                      ),
                    ),
                  ),
          ),
          Center(
            child: AnimatedOpacity(
              duration: Motion.medium,
              opacity: _canHint ? 1 : 0.35,
              child: TextButton.icon(
                onPressed: _canHint ? _hint : null,
                style: TextButton.styleFrom(foregroundColor: p.amber),
                icon: const Icon(Icons.lightbulb_outline_rounded),
                label: Text(e.hints.isEmpty
                    ? 'No hints here'
                    : _hintsShown == 0
                        ? 'Hint'
                        : 'Another hint'),
              ),
            ),
          ),
        ],
      );
    }
    return AnimatedContainer(
      duration: Motion.medium,
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, Gap.l),
      child: Readable(maxWidth: 640, child: content),
    );
  }
}
