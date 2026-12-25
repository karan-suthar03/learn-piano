import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../music/notation.dart';

/// Sound effects shipped in `assets/sounds/`.
enum Sfx { correct, wrong, star, lessonComplete, tick, tock }

/// One playing voice.
class _Voice {
  _Voice(this.handle, this.instrument);
  final SoundHandle handle;
  final String instrument;
  bool released = false;
}

/// The app's sound: polyphonic sampled piano (Salamander Grand Piano, two
/// velocity layers every minor third, pitch-shifted to the nearest sample;
/// see `tool/prepare_salamander.py`), extra timbres ('soft', 'organ', 'bell',
/// 'pure'; `tool/make_piano.py`), metronome clicks and feedback sounds.
///
/// If a real piano sample fails to load the synthesized piano WAV for that
/// note is used instead.
///
/// Never throws. Initialisation is lazy: [init] may be called any number of
/// times and is also triggered by the first [noteOn] / [sfx] / [click]. On the
/// web the engine only starts after the first pointer or key press (browsers
/// keep audio suspended until a user gesture). Samples load progressively,
/// notes near middle C first.
class PianoAudio {
  PianoAudio() : _silent = false;

  /// Does nothing at all; for tests.
  PianoAudio.silent() : _silent = true;

  static final PianoAudio instance = PianoAudio();

  static const int lowest = 36;
  static const int highest = 96;

  /// Sampled roots: C2..C7 every minor third (piano) / every tritone (synth).
  static final List<int> pianoRoots = [for (var m = lowest; m <= highest; m += 3) m];
  static final List<int> synthRoots = [for (var m = lowest; m <= highest; m += 6) m];
  static const List<String> instruments = ['piano', 'soft', 'organ', 'bell', 'pure'];

  /// Velocity at or above which the loud piano layer is used.
  static const double loudLayerFrom = 0.6;

  final bool _silent;
  bool enabled = true;
  double volume = 0.8;

  Future<void>? _initFuture;
  Completer<void>? _gestureWait;
  bool _ready = false;
  bool _listening = false;

  /// Loaded sources by key, e.g. 'loud:60', 'soft:60', 'mellow:60',
  /// 'fallback:60', 'organ:42'.
  final Map<String, AudioSource> _src = {};
  final Map<String, Future<AudioSource?>> _loading = {};
  final Set<String> _failed = {};
  final Map<Sfx, AudioSource> _sfx = {};
  final Map<int, List<_Voice>> _held = {};
  final Set<_Voice> _playbackVoices = {};
  final List<Timer> _playbackTimers = [];
  int _playbackToken = 0;
  Timer? _metronome;
  int _metronomeToken = 0;

  /// True once the audio engine is running (samples may still be loading).
  bool get ready => _ready;

  // ---------------------------------------------------------------- init --

  Future<void> init() {
    if (_silent) return Future.value();
    if (_initFuture != null) return _initFuture!;
    if (kIsWeb && !_gestureSeen) {
      _listenForGesture();
      return (_gestureWait ??= Completer<void>()).future;
    }
    return _start();
  }

  bool _gestureSeen = false;

  Future<void> _start() {
    final f = _initFuture ??= _doInit();
    final w = _gestureWait;
    if (w != null && !w.isCompleted) {
      _gestureWait = null;
      f.then(w.complete, onError: (_) => w.complete());
    }
    return f;
  }

  void _listenForGesture() {
    if (_listening) return;
    _listening = true;
    try {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
      HardwareKeyboard.instance.addHandler(_onKey);
    } catch (_) {
      _onGesture(); // no bindings (unlikely): just try
    }
  }

  void _onPointer(PointerEvent e) {
    if (e is PointerDownEvent) _onGesture();
  }

  bool _onKey(KeyEvent e) {
    if (e is KeyDownEvent) _onGesture();
    return false;
  }

  void _onGesture() {
    if (_gestureSeen) return;
    _gestureSeen = true;
    _start();
    // Remove the listeners outside the dispatch loop.
    scheduleMicrotask(() {
      try {
        GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
        HardwareKeyboard.instance.removeHandler(_onKey);
      } catch (_) {}
      _listening = false;
    });
  }

  Future<void> _doInit() async {
    try {
      final so = SoLoud.instance;
      if (!so.isInitialized) {
        await so.init(bufferSize: kIsWeb ? 2048 : 512, channels: Channels.mono);
      }
      try {
        so.setMaxActiveVoiceCount(48);
      } catch (_) {}
      _ready = true;
      for (final s in [Sfx.tick, Sfx.tock, ...Sfx.values]) {
        if (_sfx.containsKey(s)) continue;
        try {
          _sfx[s] = await so.loadAsset('assets/sounds/${_sfxFile(s)}.wav');
        } catch (_) {}
      }
      unawaited(_preload());
    } catch (_) {
      _ready = false;
      _initFuture = null; // allow a retry (e.g. after a web user gesture)
    }
  }

  /// Piano first (both layers), from middle C outward; then the others.
  Future<void> _preload() async {
    int byDistance(int a, int b) => (a - 60).abs().compareTo((b - 60).abs());
    final piano = [...pianoRoots]..sort(byDistance);
    for (final m in piano) {
      await _load('loud:$m');
      await _load('soft:$m');
    }
    for (final m in piano) {
      await _load('mellow:$m');
    }
    final synth = [...synthRoots]..sort(byDistance);
    for (final inst in ['pure', 'organ', 'bell']) {
      for (final m in synth) {
        await _load('$inst:$m');
      }
    }
  }

  static String _sfxFile(Sfx s) =>
      s == Sfx.lessonComplete ? 'lesson_complete' : s.name;

  static String _path(String key) {
    final i = key.indexOf(':');
    final kind = key.substring(0, i);
    final midi = key.substring(i + 1);
    return switch (kind) {
      'loud' || 'soft' || 'mellow' => 'assets/sounds/piano/${midi}_$kind.ogg',
      'fallback' => 'assets/sounds/piano/$midi.wav',
      _ => 'assets/sounds/synth/${kind}_$midi.wav',
    };
  }

  Future<AudioSource?> _load(String key) {
    final have = _src[key];
    if (have != null) return Future.value(have);
    if (_failed.contains(key)) {
      // Real sample missing: use the synthesized piano instead.
      if (!key.startsWith('fallback:') && !_isSynth(key)) {
        return _load('fallback:${key.substring(key.indexOf(':') + 1)}');
      }
      return Future.value();
    }
    return _loading[key] ??= () async {
      try {
        final src = await SoLoud.instance.loadAsset(_path(key));
        _src[key] = src;
        return src;
      } catch (_) {
        _failed.add(key);
        if (!key.startsWith('fallback:') && !_isSynth(key)) {
          return _load('fallback:${key.substring(key.indexOf(':') + 1)}');
        }
        return null;
      } finally {
        _loading.remove(key);
      }
    }();
  }

  static bool _isSynth(String key) =>
      key.startsWith('organ:') || key.startsWith('pure:') || key.startsWith('bell:');

  // --------------------------------------------------------------- notes --

  void noteOn(int midi, {double velocity = 0.7, String instrument = 'piano'}) {
    _noteOn(midi, velocity, instrument);
  }

  _Voice? _noteOn(int midi, double velocity, String instrument,
      {bool playback = false}) {
    if (_silent || !enabled) return null;
    try {
      if (!_ready) {
        init().then((_) {
          final v = _startNote(midi, velocity, instrument);
          if (v != null && playback) _playbackVoices.add(v);
        }, onError: (_) {});
        return null;
      }
      return _startNote(midi, velocity, instrument);
    } catch (_) {
      return null;
    }
  }

  /// Layer key prefix and gain for an instrument at a velocity.
  static (String layer, double gain) _layer(String instrument, double v) {
    v = v.clamp(0.0, 1.0);
    switch (instrument) {
      case 'soft':
        return ('mellow', 0.3 + 0.7 * v);
      case 'organ':
        return ('organ', 0.45 + 0.35 * v); // organs barely respond to touch
      case 'bell':
        return ('bell', 0.25 + 0.75 * v);
      case 'pure':
        return ('pure', 0.3 + 0.6 * v);
      default:
        if (v >= loudLayerFrom) {
          return ('loud', 0.55 + 0.45 * (v - loudLayerFrom) / (1 - loudLayerFrom));
        }
        return ('soft', 0.3 + 0.7 * v / loudLayerFrom);
    }
  }

  _Voice? _startNote(int midi, double velocity, String instrument) {
    if (!_ready || midi < 21 || midi > 108) return null;
    if (!instruments.contains(instrument)) instrument = 'piano';
    final (layer, gain) = _layer(instrument, velocity);
    final roots = _isSynth('$layer:') ? synthRoots : pianoRoots;
    final root = _nearest(roots, midi);
    // Best available source: wanted layer at the nearest root, else any
    // loaded alternative close by (so early notes are not lost while loading).
    final candidates = <String>[
      '$layer:$root',
      if (layer == 'mellow') 'soft:$root',
      if (layer == 'loud') 'soft:$root',
      if (layer == 'soft') 'loud:$root',
      'fallback:$root',
    ];
    for (final k in candidates) {
      final s = _src[k];
      if (s != null) {
        final g = k.startsWith(layer) ? gain : gain * (k.startsWith('loud') ? 0.7 : 1.0);
        return _play(midi, root, s, g, instrument);
      }
    }
    // Nearest loaded root of the wanted layer within a fourth.
    for (var d = 1; d <= 5; d++) {
      for (final r in [root - d, root + d]) {
        final s = _src['$layer:$r'];
        if (s != null) return _play(midi, r, s, gain, instrument);
      }
    }
    // Not loaded yet: load it and play if it arrives quickly.
    final asked = DateTime.now();
    _load('$layer:$root').then((s) {
      if (s != null && DateTime.now().difference(asked).inMilliseconds < 250) {
        _play(midi, root, s, gain, instrument);
      }
    }, onError: (_) {});
    return null;
  }

  static int _nearest(List<int> roots, int midi) {
    var best = roots.first;
    for (final r in roots) {
      if ((r - midi).abs() < (best - midi).abs()) best = r;
    }
    return best;
  }

  _Voice? _play(int midi, int root, AudioSource src, double gain, String instrument) {
    try {
      final so = SoLoud.instance;
      final vol = (volume * gain).clamp(0.0, 1.0);
      final loop = instrument == 'organ' || instrument == 'pure';
      final h = so.play(src, volume: loop ? 0 : vol, looping: loop);
      if (midi != root) {
        so.setRelativePlaySpeed(h, math.pow(2, (midi - root) / 12).toDouble());
      }
      if (loop) so.fadeVolume(h, vol, const Duration(milliseconds: 12));
      final v = _Voice(h, instrument);
      (_held[midi] ??= []).add(v);
      return v;
    } catch (_) {
      return null;
    }
  }

  static Duration _releaseOf(String instrument) => switch (instrument) {
        'organ' => const Duration(milliseconds: 60),
        'pure' => const Duration(milliseconds: 120),
        'bell' => const Duration(milliseconds: 900),
        'soft' => const Duration(milliseconds: 450),
        _ => const Duration(milliseconds: 320), // damper falling on the strings
      };

  void _release(_Voice v) {
    if (v.released) return;
    v.released = true;
    try {
      final r = _releaseOf(v.instrument);
      SoLoud.instance.fadeVolume(v.handle, 0, r);
      SoLoud.instance.scheduleStop(v.handle, r);
    } catch (_) {}
  }

  void noteOff(int midi) {
    if (_silent) return;
    try {
      final vs = _held.remove(midi);
      if (vs == null) return;
      for (final v in vs) {
        _release(v);
        _playbackVoices.remove(v);
      }
    } catch (_) {}
  }

  void _releaseVoice(int midi, _Voice v) {
    _release(v);
    _playbackVoices.remove(v);
    final l = _held[midi];
    if (l != null) {
      l.remove(v);
      if (l.isEmpty) _held.remove(midi);
    }
  }

  // ------------------------------------------------------------ playback --

  /// Waits until [sw] reaches [ms] (re-checks, so timer lateness never
  /// accumulates).
  static Future<void> _until(Stopwatch sw, double ms) async {
    while (true) {
      final left = ms - sw.elapsedMicroseconds / 1000.0;
      if (left <= 0.5) return;
      await Future<void>.delayed(Duration(microseconds: (left * 1000).round()));
    }
  }

  /// Plays [events] in time; rests are silent, chords sound together.
  /// Each event lasts `beats * 60 / bpm` seconds; onsets are scheduled from
  /// one start time (no drift). Uses each event's `velocity`, `instrument`
  /// and `gate` (staccato). Completes at the end or when [stopPlayback] is
  /// called.
  Future<void> playEvents(List<StaffEvent> events,
      {int bpm = 90, void Function(int index)? onEvent}) async {
    final token = ++_playbackToken;
    if (_silent) {
      // Tests: report every event at once and schedule nothing (fake time).
      for (var i = 0; i < events.length; i++) {
        try {
          onEvent?.call(i);
        } catch (_) {}
      }
      return;
    }
    try {
      await init();
      if (token != _playbackToken) return;
      final msPerBeat = 60000.0 / (bpm <= 0 ? 90 : bpm);
      final sw = Stopwatch()..start();
      const lead = 30.0; // ms, lets the first onset be on time too
      var beat = 0.0;
      for (var i = 0; i < events.length; i++) {
        final e = events[i];
        final onset = lead + beat * msPerBeat;
        await _until(sw, onset);
        if (token != _playbackToken) return;
        try {
          onEvent?.call(i);
        } catch (_) {}
        final len = e.beats * msPerBeat;
        if (!e.isRest && !_silent) {
          final vel = _velocityOf(e);
          final inst = _instrumentOf(e);
          final gate = _gateOf(e);
          for (final p in e.pitches) {
            final m = p.midi;
            final v = _noteOn(m, vel, inst, playback: true);
            if (v == null) continue;
            _playbackVoices.add(v);
            final off = onset + len * gate - (gate < 1 ? 0 : 8);
            final wait = off - sw.elapsedMicroseconds / 1000.0;
            _playbackTimers.add(Timer(
                Duration(microseconds: (math.max(0.0, wait) * 1000).round()),
                () => _releaseVoice(m, v)));
          }
        }
        beat += e.beats;
      }
      await _until(sw, lead + beat * msPerBeat);
      _playbackTimers.removeWhere((t) => !t.isActive);
    } catch (_) {}
  }

  static double _velocityOf(StaffEvent e) => e.velocity.clamp(0.0, 1.0);
  static String _instrumentOf(StaffEvent e) => e.instrument;
  static double _gateOf(StaffEvent e) => e.gate.clamp(0.05, 1.0);

  void stopPlayback() {
    _playbackToken++;
    if (_silent) return;
    try {
      for (final t in _playbackTimers) {
        t.cancel();
      }
      _playbackTimers.clear();
      for (final v in _playbackVoices.toList()) {
        _release(v);
      }
      _playbackVoices.clear();
      for (final m in _held.keys.toList()) {
        _held[m]!.removeWhere((v) => v.released);
        if (_held[m]!.isEmpty) _held.remove(m);
      }
    } catch (_) {}
  }

  // ----------------------------------------------------------- metronome --

  /// Metronome click; [accent] for the downbeat.
  void click({bool accent = false}) => sfx(accent ? Sfx.tick : Sfx.tock);

  /// Drift-free metronome: beat `n` sounds at `n * 60 / bpm` s after the
  /// start (from one Stopwatch). [onBeat] gets the beat number from 0.
  /// Calling it again restarts; [stopMetronome] stops.
  void startMetronome(int bpm,
      {int beatsPerBar = 4, void Function(int beat)? onBeat}) {
    stopMetronome();
    if (_silent) return;
    final token = _metronomeToken;
    final ms = 60000.0 / (bpm <= 0 ? 90 : bpm);
    final sw = Stopwatch()..start();
    var n = 0;
    void tick() {
      if (token != _metronomeToken) return;
      click(accent: beatsPerBar > 0 && n % beatsPerBar == 0);
      try {
        onBeat?.call(n);
      } catch (_) {}
      n++;
      final wait = n * ms - sw.elapsedMicroseconds / 1000.0;
      _metronome = Timer(
          Duration(microseconds: (math.max(0.0, wait) * 1000).round()), tick);
    }

    tick();
  }

  void stopMetronome() {
    _metronomeToken++;
    _metronome?.cancel();
    _metronome = null;
  }

  // ----------------------------------------------------------------- sfx --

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
