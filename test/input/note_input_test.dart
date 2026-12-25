import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/theme.dart';
import 'package:learn_piano/input/midi_input.dart';
import 'package:learn_piano/input/note_input.dart';
import 'package:learn_piano/widgets/piano_keyboard.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(List<int> downs, List<int> ups) => MaterialApp(
      theme: ThemeData(extensions: const [Palette.light]),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 800,
            child: PianoKeyboard(low: 60, high: 72, sound: false, onDown: downs.add, onUp: ups.add),
          ),
        ),
      ),
    );

void main() {
  final hub = NoteInput.instance;
  setUp(hub.resetForTest);

  test('MIDI parsing', () {
    final on = parseMidiNote([0x91, 60, 100])!;
    expect([on.on, on.midi, on.velocity, on.channel], [true, 60, 100, 1]);
    expect(parseMidiNote([0x90, 60, 0])!.on, isFalse);
    expect(parseMidiNote([0x80, 62, 40])!.on, isFalse);
    expect(parseMidiNote([0xB0, 64, 127]), isNull); // sustain pedal
    expect(parseMidiNote([0xF8]), isNull); // clock
  });

  test('hub tracks held notes per source', () async {
    final seen = <NoteEvent>[];
    final sub = hub.events.listen(seen.add);
    hub.noteOn(60, source: NoteSource.midi);
    hub.noteOn(60, source: NoteSource.screen);
    expect(hub.held, {60});
    expect(hub.externallyHeld, {60});
    hub.noteOff(60, source: NoteSource.midi);
    expect(hub.externallyHeld, isEmpty);
    expect(hub.held, {60});
    hub.noteOff(60, source: NoteSource.screen);
    hub.noteOff(60, source: NoteSource.screen); // duplicate ignored
    await Future<void>.delayed(Duration.zero);
    expect(seen.length, 4);
    expect(hub.playedLocallyWithin(60, const Duration(seconds: 1)), isTrue);
    expect(hub.playedLocallyWithin(61, const Duration(seconds: 1)), isFalse);
    await sub.cancel();
  });

  testWidgets('MIDI notes reach the keyboard callbacks', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(downs, ups));
    MidiInput.instance.handleBytes([0x90, 64, 90]);
    await tester.pump();
    expect(downs, [64]);
    expect(hub.externallyHeld, {64});
    MidiInput.instance.handleBytes([0x80, 64, 0]);
    await tester.pump();
    expect(ups, [64]);
  });

  testWidgets('mic notes and releaseAll', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(downs, ups));
    hub.noteOn(67, source: NoteSource.mic);
    hub.noteOn(69, source: NoteSource.mic);
    await tester.pump();
    hub.releaseAll(NoteSource.mic);
    await tester.pump();
    expect(downs, [67, 69]);
    expect(ups..sort(), [67, 69]);
  });

  testWidgets('on-screen taps are published and not echoed back', (tester) async {
    final downs = <int>[], ups = <int>[];
    await tester.pumpWidget(_host(downs, ups));
    final box = tester.getRect(find.byType(PianoKeyboard));
    await tester.tapAt(Offset(box.left + 250, box.bottom - 10));
    await tester.pump();
    expect(downs, [64]);
    expect(ups, [64]);
    final last = hub.lastEvent!;
    expect([last.on, last.midi, last.source], [false, 64, NoteSource.screen]);
    expect(hub.held, isEmpty);
  });
}
