import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/app/theme.dart';
import 'package:learn_piano/lessons/model.dart';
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
          audio: PianoAudio.silent(),
        ),
      ),
    );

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
}
