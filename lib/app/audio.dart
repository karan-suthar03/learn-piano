import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../music/notation.dart';

/// Sound effects shipped in `assets/sounds/`.
enum Sfx { correct, wrong, star, lessonComplete, tick, tock }

/// The app's sound: polyphonic piano samples (one WAV per MIDI note 36..96,
/// made by `tool/make_piano.py`), metronome clicks and feedback sounds.
///
/// Never throws. Initialisation is lazy: [init] may be called any number of
/// times and is also triggered by the first [noteOn] / [sfx] / [click] (on the
/// web the audio context may only start after a user gesture).
class PianoAudio {
  PianoAudio() : _silent = false;

  /// Does nothing at all; for tests.
  PianoAudio.silent() : _silent = true;

  static final PianoAudio instance = PianoAudio();

  static const int lowest = 36;
  static const int highest = 96;
  static const Duration _release = Duration(milliseconds: 250);

  final bool _silent;
  bool enabled = true;
  double volume = 0.8;

  Future<void>? _initFuture;
  bool _ready = false;
  final Map<int, AudioSource> _notes = {};
  final Map<int, Future<AudioSource?>> _loading = {};
  final Map<Sfx, AudioSource> _sfx = {};
  final Map<int, List<SoundHandle>> _held = {};
  int _playbackToken = 0;

  /// True once the audio engine is running (samples may still be loading).
  bool get ready => _ready;

  Future<void> init() {
    if (_silent) return Future.value();
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    try {
      final so = SoLoud.instance;
      if (!so.isInitialized) {
        await so.init(bufferSize: kIsWeb ? 2048 : 512, channels: Channels.mono);
      }
      _ready = true;
      for (final s in Sfx.values) {
        try {
          _sfx[s] = await so.loadAsset('assets/sounds/${_sfxFile(s)}.wav');
        } catch (_) {}
      }
      // Preload notes from the middle outward so common notes arrive first.
      final order = List.generate(highest - lowest + 1, (i) => lowest + i)
        ..sort((a, b) => (a - 60).abs().compareTo((b - 60).abs()));
      for (final m in order) {
        await _load(m);
      }
    } catch (_) {
      _initFuture = null; // allow a retry (e.g. after a web user gesture)
    }
  }

  static String _sfxFile(Sfx s) =>
      s == Sfx.lessonComplete ? 'lesson_complete' : s.name;

  Future<AudioSource?> _load(int midi) {
    final have = _notes[midi];
    if (have != null) return Future.value(have);
    return _loading[midi] ??= () async {
      try {
        final src =
            await SoLoud.instance.loadAsset('assets/sounds/piano/$midi.wav');
        _notes[midi] = src;
        return src;
      } catch (_) {
        return null;
      } finally {
        _loading.remove(midi);
      }
    }();
  }

  void noteOn(int midi, {double velocity = 0.8}) {
    if (_silent || !enabled) return;
    try {
      if (!_ready) {
        init().then((_) => _start(midi, velocity), onError: (_) {});
        return;
      }
      _start(midi, velocity);
    } catch (_) {}
  }

  void _start(int midi, double velocity) {
    if (!_ready || midi < lowest - 24 || midi > highest + 24) return;
    // Out-of-range notes reuse the nearest octave sample, pitch-shifted.
    var base = midi;
    while (base < lowest) {
      base += 12;
    }
    while (base > highest) {
      base -= 12;
    }
    final speed = midi == base ? 1.0 : _pow2((midi - base) / 12);
    final src = _notes[base];
    if (src == null) {
      _load(base).then((s) {
        if (s != null) _playNote(midi, s, velocity, speed);
      }, onError: (_) {});
      return;
    }
    _playNote(midi, src, velocity, speed);
  }

  static double _pow2(double x) {
    var r = 1.0;
    final n = x.round();
    for (var i = 0; i < n.abs(); i++) {
      r = n > 0 ? r * 2 : r / 2;
    }
    return r;
  }

  void _playNote(int midi, AudioSource src, double velocity, double speed) {
    try {
      final so = SoLoud.instance;
      final h = so.play(src,
          volume: (volume * velocity.clamp(0.05, 1.0)).clamp(0.0, 1.0));
      if (speed != 1.0) so.setRelativePlaySpeed(h, speed);
      (_held[midi] ??= []).add(h);
    } catch (_) {}
  }

  void noteOff(int midi) {
    if (_silent) return;
    try {
      final hs = _held.remove(midi);
      if (hs == null) return;
      for (final h in hs) {
        try {
          SoLoud.instance.fadeVolume(h, 0, _release);
          SoLoud.instance.scheduleStop(h, _release);
        } catch (_) {}
      }
    } catch (_) {}
  }

  /// Plays [events] in time; rests are silent, chords sound together.
  /// Each event lasts `beats * 60 / bpm` seconds. Completes at the end or
  /// when [stopPlayback] is called.
  Future<void> playEvents(List<StaffEvent> events,
      {int bpm = 90, void Function(int index)? onEvent}) async {
    final token = ++_playbackToken;
    try {
      if (!_silent) await init();
      final spb = 60.0 / (bpm <= 0 ? 90 : bpm);
      for (var i = 0; i < events.length; i++) {
        if (token != _playbackToken) return;
        final e = events[i];
        try {
          onEvent?.call(i);
        } catch (_) {}
        final midis = e.isRest ? const <int>[] : e.pitches.map((p) => p.midi).toList();
        for (final m in midis) {
          noteOn(m);
        }
        final ms = (e.beats * spb * 1000).round();
        await Future<void>.delayed(Duration(milliseconds: ms));
        for (final m in midis) {
          noteOff(m);
        }
      }
    } catch (_) {}
  }

  void stopPlayback() {
    _playbackToken++;
    if (_silent) return;
    try {
      for (final m in _held.keys.toList()) {
        noteOff(m);
      }
    } catch (_) {}
  }

  /// Metronome click; [accent] for the downbeat.
  void click({bool accent = false}) => sfx(accent ? Sfx.tick : Sfx.tock);

  void sfx(Sfx s) {
    if (_silent || !enabled) return;
    try {
      if (!_ready) {
        init().then((_) => _playSfx(s), onError: (_) {});
        return;
      }
      _playSfx(s);
    } catch (_) {}
  }

  void _playSfx(Sfx s) {
    try {
      final src = _sfx[s];
      if (src != null) SoLoud.instance.play(src, volume: volume.clamp(0.0, 1.0));
    } catch (_) {}
  }
}
