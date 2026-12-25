import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/app/theme.dart';
import 'package:learn_piano/lessons/model.dart';
import 'package:learn_piano/music/notation.dart';
import 'package:learn_piano/screens/exercise_view.dart';
import 'package:learn_piano/widgets/piano_keyboard.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Exercise e, void Function(bool) onDone, {void Function(ExerciseOutcome)? onOutcome}) =>
    MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: ExerciseView(
          exercise: e,
          onDone: onDone,
          onOutcome: onOutcome,
          audio: _QuietAudio(),
        ),
      ),
    );

/// Silent audio that records play requests and returns at once (the real
/// silent player waits on a wall-clock Stopwatch, which fake time can't move).
class _QuietAudio extends PianoAudio {
  _QuietAudio() : super.silent();
  static final played = <List<StaffEvent>>[];
  @override
  Future<void> playEvents(List<StaffEvent> events,
      {int bpm = 90, void Function(int index)? onEvent}) async {
    played.add(events);
  }
}

/// Lets playback (and its short note timers) finish, then disposes.
Future<void> drain(WidgetTester t) async {
  for (var i = 0; i < 20; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
  await t.pumpWidget(const SizedBox());
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  final choice = Exercise.fromJson({
    'id': 't-e1',
    'type': 'choice',
    'prompt': 'Which note is this?',
    'options': ['E', 'F', 'G', 'A'],
    'answer': 2,
    'hints': ['It sits on a line.'],
    'explain': 'G sits on the second line.',
    'pattern': 'p',
  });

  testWidgets('choice: right first time', (t) async {
    bool? result;
    await t.pumpWidget(host(choice, (r) => result = r));
    await t.tap(find.text('G'));
    await t.pumpAndSettle();
    expect(find.text('G sits on the second line.'), findsOneWidget);
    await t.tap(find.text('CONTINUE'));
    expect(result, isTrue);
  });

  testWidgets('choice: wrong then number key, then Space', (t) async {
    bool? result;
    ExerciseOutcome? out;
    await t.pumpWidget(host(choice, (r) => result = r, onOutcome: (o) => out = o));
    await t.pump();
    await t.tap(find.text('E'));
    await t.pumpAndSettle();
    expect(find.textContaining('Not that one'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.digit3);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(result, isFalse);
    expect(out!.mistakes, 1);
  });

  testWidgets('choice: hint means not first try', (t) async {
    bool? result;
    await t.pumpWidget(host(choice, (r) => result = r));
    await t.tap(find.text('Hint'));
    await t.pump();
    expect(find.text('It sits on a line.'), findsOneWidget);
    await t.tap(find.text('G'));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isFalse);
  });

  final key = Exercise.fromJson({
    'id': 't-e2',
    'type': 'key',
    'prompt': 'Tap any C.',
    'answer': ['C4'],
    'anyOctave': true,
    'keys': 'C3-C5',
    'pattern': 'find-c',
  });

  Future<void> tapKey(WidgetTester t, int midi) async {
    final kb = t.widget<PianoKeyboard>(find.byType(PianoKeyboard));
    kb.onDown!(midi);
    kb.onUp?.call(midi);
    await t.pump();
  }

  testWidgets('key: any octave accepted', (t) async {
    bool? result;
    await t.pumpWidget(host(key, (r) => result = r));
    await tapKey(t, 48);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isTrue);
  });

  testWidgets('key: wrong key flashes and waits', (t) async {
    bool? result;
    await t.pumpWidget(host(key, (r) => result = r));
    await tapKey(t, 50);
    expect(find.textContaining('Not that one'), findsOneWidget);
    expect(find.text('CONTINUE'), findsNothing);
    await t.pump(const Duration(seconds: 1));
    await tapKey(t, 60);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isFalse);
  });

  testWidgets('sequence with a chord', (t) async {
    final seq = Exercise.fromJson({
      'id': 't-e3',
      'type': 'sequence',
      'prompt': 'Play this.',
      'staff': {'clef': 'treble', 'notes': ['C4/q', 'C4+E4+G4/h']},
      'answer': ['C4', 'C4+E4+G4'],
      'pattern': 'x',
    });
    bool? result;
    await t.pumpWidget(host(seq, (r) => result = r));
    await tapKey(t, 60);
    await tapKey(t, 64);
    await tapKey(t, 67);
    expect(find.text('CONTINUE'), findsNothing);
    await tapKey(t, 60);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isTrue);
  });

  testWidgets('choice: optionPlay adds a speaker per option', (t) async {
    final ex = Exercise.fromJson({
      'id': 't-e4',
      'type': 'choice',
      'prompt': 'Which is louder?',
      'options': ['First', 'Second'],
      'optionPlay': [
        ['C4/q:p'],
        ['C4/q:f']
      ],
      'instrument': 'pure',
      'answer': 1,
      'pattern': 'loud',
    });
    expect(ex.instrument, 'pure');
    await t.pumpWidget(host(ex, (_) {}));
    expect(find.byKey(const ValueKey('option-play-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('option-play-1')), findsOneWidget);
    _QuietAudio.played.clear();
    await t.tap(find.byKey(const ValueKey('option-play-1')));
    await t.pump(const Duration(seconds: 2));
    expect(_QuietAudio.played.single.single.instrument, 'pure');
    expect(_QuietAudio.played.single.single.velocity, 0.8);
    expect(ex.playable(ex.optionPlay[1]).single.instrument, 'pure');
    await drain(t);
  });

  testWidgets('degree: tap the key (any octave)', (t) async {
    final ex = Exercise.fromJson({
      'id': 't-e5',
      'type': 'degree',
      'prompt': 'Find the note you hear.',
      'key': 'C',
      'play': ['E4/q'],
      'answer': ['E4'],
      'pattern': 'degree-3',
    });
    expect(ex.anyOctave, isTrue);
    expect(ex.degreePlay.length, 6);
    bool? result;
    await t.pumpWidget(host(ex, (r) => result = r));
    await tapKey(t, 62);
    expect(find.textContaining('Not that one'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await tapKey(t, 52);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isFalse);
    await drain(t);
  });

  testWidgets('degree: choose among degrees', (t) async {
    final ex = Exercise.fromJson({
      'id': 't-e6',
      'type': 'degree',
      'prompt': 'Which degree is it?',
      'key': 'G',
      'play': ['D4/h'],
      'options': ['1', '3', '5'],
      'answer': 2,
      'pattern': 'degree-5',
    });
    bool? result;
    await t.pumpWidget(host(ex, (r) => result = r));
    expect(find.byType(PianoKeyboard), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.digit3);
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isTrue);
    await drain(t);
  });

  testWidgets('sequence: tied note is one step; wait mode has no timing', (t) async {
    final seq = Exercise.fromJson({
      'id': 't-e7',
      'type': 'sequence',
      'prompt': 'Play this.',
      'staff': {'clef': 'treble', 'notes': ['C4/h~', 'C4/q', 'D4/q']},
      'answer': ['C4', 'D4'],
      'pattern': 'x',
    });
    bool? result;
    await t.pumpWidget(host(seq, (r) => result = r));
    await tapKey(t, 60);
    await t.pump(const Duration(seconds: 7));
    await tapKey(t, 62);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('CONTINUE'));
    expect(result, isTrue);
  });

  testWidgets('sequence: tempoMode scores timing', (t) async {
    final seq = Exercise.fromJson({
      'id': 't-e8',
      'type': 'sequence',
      'prompt': 'Play this in time.',
      'staff': {'clef': 'treble', 'notes': ['C4/q', 'D4/q']},
      'answer': ['C4', 'D4'],
      'bpm': 60,
      'tempoMode': true,
      'pattern': 'x',
    });
    expect(seq.tempoMode, isTrue);
    bool? result;
    await t.pumpWidget(host(seq, (r) => result = r));
    // Real clock (Stopwatch): two instant taps are far too early.
    await tapKey(t, 60);
    await tapKey(t, 62);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.textContaining('out of time'), findsOneWidget);
    await t.tap(find.text('CONTINUE'));
    expect(result, isFalse);
  });
}
