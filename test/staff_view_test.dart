import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/music/notation.dart';
import 'package:learn_piano/music/theory.dart';
import 'package:learn_piano/widgets/staff_view.dart';

Staff s(String clef, List<String> notes, {String? key, String? time}) => Staff.fromJson(
    {'clef': clef, 'key': key, 'time': time, 'notes': notes});

final samples = <String, (Staff, int?, bool)>{
  'treble': (s('treble', ['C4/q', 'E4/q', 'G4/q', 'C5/q', 'A5/h', 'C6/h'], time: '4/4'), 1, true),
  'bass': (s('bass', ['G2/q', 'B2/q', 'D3/q', 'F3/q', 'C4/w'], time: '4/4'), null, false),
  'grand': (s('grand', ['C4+E4+G4/h', 'C3+G3/h', 'F2/q', 'D5/q', 'B3/h'], time: '4/4', key: 'D'), 2, true),
  'keys': (s('treble', ['Bb4/q', 'Eb5/q', 'E5/q', 'F4/q', 'F#4/w'], key: 'Eb', time: '4/4'), null, false),
  'rests': (s('treble', ['r/w', 'r/h', 'r/q', 'r/8', 'r/16', 'r/16', 'D5/h.', 'r/q'], time: '3/4'), null, false),
  'chords': (s('treble', ['C4+D4+G4/q', 'F5+G5+B5/q', 'D4+F#4+A4/h', 'Gb4+Bb4+Db5/w'], time: '4/4'), null, false),
  'eighths': (
    s('treble', ['C5/8', 'D5/8', 'E4/8', 'G4/8', 'A4/16', 'B4/16', 'C5/16', 'D5/16', 'F5/8.', 'E5/16', 'G4/8', 'r/8', 'C4/q.', 'D4/8'],
        time: '4/4', key: 'G'),
    0,
    false
  ),
  'long': (
    s('treble', [for (var i = 0; i < 48; i++) '${'CDEFGAB'[i % 7]}${4 + (i ~/ 7) % 2}/q'], time: '4/4'),
    null,
    false
  ),
  'expression': (
    s('treble', ['r/q', 'C4/8t:p', 'D4/8t', 'E4/8t', 'G4/h~', 'G4/q', 'A4/q.s:f', 'B4/q>', 'C5/qt', 'B4/qt', 'A4/qt:ff'],
        time: '4/4'),
    null,
    true
  ),
  'sixeight': (s('bass', ['C3/8', 'E3/8', 'G3/8', 'C4/q.', 'r/q.', 'E2/8', 'F2/8', 'A#2/8'], time: '6/8', key: 'F'), null, false),
};

void main() {
  group('positions', () {
    test('treble and bass lines', () {
      expect(staffPosition(Pitch.parse('E4'), Clef.treble), 0);
      expect(staffPosition(Pitch.parse('F5'), Clef.treble), 8);
      expect(staffPosition(Pitch.parse('C4'), Clef.treble), -2);
      expect(staffPosition(Pitch.parse('G2'), Clef.bass), 0);
      expect(staffPosition(Pitch.parse('A3'), Clef.bass), 8);
      expect(staffPosition(Pitch.parse('C4'), Clef.grand), -2); // treble ledger
      expect(staffPosition(Pitch.parse('B3'), Clef.grand), 9); // above bass
      expect(onTrebleStaff(Pitch.parse('C4')), isTrue);
      expect(onTrebleStaff(Pitch.parse('B3')), isFalse);
    });
    test('dynamics drawn only when they change', () {
      final st = s('treble', ['C4/q:p', 'D4/q:p', 'E4/q', 'F4/q:f']);
      expect(dynamicMarks(st.events), [0, 3]);
      expect(dynamicGlyph('ff'), 0xE52F);
      expect(dynamicGlyph('p'), 0xE520);
    });
    test('triplet groups', () {
      final st = s('treble', ['C4/8t', 'D4/8t', 'E4/8t', 'C4/q', 'C4/qt', 'C4/8t', 'C4/8t', 'C4/qt']);
      expect(tripletGroups(st.events), [
        [0, 1, 2],
        [4, 5, 6, 7],
      ]);
    });
    test('key signatures', () {
      expect(keySignaturePositions(2, Clef.treble), [8, 5]);
      expect(keySignaturePositions(-3, Clef.bass), [2, 5, 1]);
    });
    test('stems', () {
      expect(stemUp([2]), isTrue);
      expect(stemUp([4]), isFalse);
      expect(stemUp([0, 9]), isFalse);
    });
    test('accidentals follow key and bar', () {
      final a = accidentalsToShow(s('treble', ['F#4/q', 'F4/q', 'F4/q', 'F#4/q', 'F#4/q'], key: 'G', time: '4/4'));
      expect(a, [
        [null],
        [0],
        [null],
        [1],
        [null], // new bar: F# is in the key
      ]);
    });
  });

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final font = FontLoader('Bravura')..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
    await font.load();
  });

  testWidgets('pumps staffs and renders PNGs', (tester) async {
    final out = Platform.environment['STAFF_PNG'];
    for (final entry in samples.entries) {
      final (staff, cursor, letters) = entry.value;
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: Container(
                color: Colors.white,
                width: 560,
                child: StaffView(
                  staff: staff,
                  cursor: cursor,
                  letterNames: letters,
                  eventColors: const {0: Colors.green},
                  height: staff.clef == Clef.grand ? 220 : 140,
                ),
              ),
            ),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      if (out != null) {
        await tester.runAsync(() async {
          final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final img = await b.toImage(pixelRatio: 2);
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/staff_${entry.key}.png').writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
    }
  });
}
