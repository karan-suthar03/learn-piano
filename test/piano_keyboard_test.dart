import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/theme.dart';
import 'package:learn_piano/widgets/piano_keyboard.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(int low, int high, List<int> downs, List<int> ups) => MaterialApp(
      theme: ThemeData(extensions: const [Palette.light]),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 800,
            child: PianoKeyboard(
              low: low,
              high: high,
              sound: false,
              onDown: downs.add,
              onUp: ups.add,
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('tapping a white key gives the right midi', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(60, 72, downs, ups));
    final box = tester.getRect(find.byType(PianoKeyboard));
    // 8 white keys, 100 px each. Bottom of the 3rd white key = E4.
    await tester.tapAt(Offset(box.left + 250, box.bottom - 10));
    await tester.pump();
    expect(downs, [64]);
    expect(ups, [64]);
  });

  testWidgets('black key hit test', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(60, 72, downs, ups));
    final box = tester.getRect(find.byType(PianoKeyboard));
    await tester.tapAt(Offset(box.left + 92, box.top + 30)); // C#4
    await tester.tapAt(Offset(box.left + 400, box.top + 30)); // F#4 (near F/G line)
    await tester.tapAt(Offset(box.left + 50, box.top + 30)); // top of C, no black
    await tester.pump();
    expect(downs, [61, 66, 60]);
  });

  testWidgets('drag glissando', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(60, 72, downs, ups));
    final box = tester.getRect(find.byType(PianoKeyboard));
    final g = await tester.startGesture(Offset(box.left + 50, box.bottom - 10));
    await g.moveTo(Offset(box.left + 150, box.bottom - 10));
    await g.moveTo(Offset(box.left + 250, box.bottom - 10));
    await g.up();
    await tester.pump();
    expect(downs, [60, 62, 64]);
    expect(ups, [60, 62, 64]);
  });

  testWidgets('computer key a gives C, z/x shift octave', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(48, 84, downs, ups));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    expect(downs, [60]);
    expect(ups, [60]);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    expect(downs.last, 61);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyX);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    expect(downs.last, 72);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyX); // 84 is the top C
    await tester.sendKeyEvent(LogicalKeyboardKey.keyX); // cannot go further
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    expect(downs.last, 84);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyEvent(LogicalKeyboardKey.semicolon);
    expect(downs.last, 64); // base C3 + E'
  });

  testWidgets('narrow keyboard scrolls, dark theme paints', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: Brightness.dark, extensions: const [Palette.dark]),
      home: const Scaffold(
        body: SizedBox(
          width: 300,
          child: PianoKeyboard(low: 21, high: 108, sound: false, labels: true),
        ),
      ),
    ));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
