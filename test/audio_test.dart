import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/music/notation.dart';

void main() {
  test('silent PianoAudio never throws', () async {
    final a = PianoAudio.silent();
    await a.init();
    a.noteOn(60);
    a.noteOff(60);
    a.click();
    a.click(accent: true);
    for (final s in Sfx.values) {
      a.sfx(s);
    }
    final seen = <int>[];
    await a.playEvents([StaffEvent.parse('C4/16'), StaffEvent.parse('C4/16')],
        bpm: 600, onEvent: seen.add);
    expect(seen, [0, 1]);
    a.stopPlayback();
    expect(a.ready, isFalse);
  });

  test('piano samples and sfx exist', () {
    for (var m = PianoAudio.lowest; m <= PianoAudio.highest; m++) {
      expect(File('assets/sounds/piano/$m.wav').existsSync(), isTrue, reason: '$m');
    }
    for (final n in ['correct', 'wrong', 'star', 'lesson_complete', 'tick', 'tock']) {
      expect(File('assets/sounds/$n.wav').existsSync(), isTrue, reason: n);
    }
  });
}
