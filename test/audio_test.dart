import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/app/audio.dart';
import 'package:learn_piano/music/notation.dart';

void main() {
  test('silent PianoAudio never throws', () async {
    final a = PianoAudio.silent();
    await a.init();
    a.noteOn(60);
    a.noteOn(61, velocity: 0.2, instrument: 'soft');
    for (final i in PianoAudio.instruments) {
      a.noteOn(72, velocity: 1.0, instrument: i);
    }
    a.noteOn(60, instrument: 'kazoo');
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

  test('silent playEvents and metronome schedule nothing', () async {
    final a = PianoAudio.silent();
    final seen = <int>[];
    final sw = Stopwatch()..start();
    await a.playEvents(List.generate(10, (_) => StaffEvent.parse('C4/w')),
        bpm: 30, onEvent: seen.add);
    expect(seen.length, 10);
    expect(sw.elapsedMilliseconds, lessThan(100));
    final beats = <int>[];
    a.startMetronome(600, onBeat: beats.add);
    a.stopMetronome();
    expect(beats, isEmpty);
  });

  test('piano samples, fallback, synth and sfx exist', () {
    var total = 0;
    for (final m in PianoAudio.pianoRoots) {
      for (final l in ['soft', 'loud', 'mellow']) {
        final f = File('assets/sounds/piano/${m}_$l.ogg');
        expect(f.existsSync(), isTrue, reason: '$m $l');
        total += f.lengthSync();
      }
      final w = File('assets/sounds/piano/$m.wav');
      expect(w.existsSync(), isTrue, reason: 'fallback $m');
      total += w.lengthSync();
    }
    for (final m in PianoAudio.synthRoots) {
      for (final i in ['organ', 'bell', 'pure']) {
        expect(File('assets/sounds/synth/${i}_$m.wav').existsSync(), isTrue, reason: '$i $m');
      }
    }
    expect(total, lessThan(6 * 1000 * 1000));
    for (final n in ['correct', 'wrong', 'star', 'lesson_complete', 'tick', 'tock']) {
      expect(File('assets/sounds/$n.wav').existsSync(), isTrue, reason: n);
    }
  });
}
