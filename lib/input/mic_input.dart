import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'note_input.dart';
import 'pitch.dart';

/// Listens to an acoustic piano through the microphone. Monophonic: one note
/// at a time. Off unless the learner turns it on in Settings.
class MicInput extends ChangeNotifier {
  MicInput._();
  static final MicInput instance = MicInput._();

  static const _prefKey = 'input.mic';
  static const _rate = 44100;

  AudioRecorder? _rec;
  StreamSubscription<Uint8List>? _sub;
  PitchPipeline? _pipe;
  bool _restored = false;

  /// The learner's choice (persisted).
  bool enabled = false;

  /// Actually listening right now.
  bool listening = false;
  String? error;

  /// Currently sounding detected note, or null.
  int? note;

  /// Latest pitch estimate (for the tuning check), 0 when unvoiced.
  double hz = 0;
  double clarity = 0;
  double level = 0;
  DateTime _lastUi = DateTime.fromMillisecondsSinceEpoch(0);

  /// Restores the saved choice once and starts listening if it was on.
  Future<void> restore() async {
    if (_restored || !NoteInput.devicesAllowed) return;
    _restored = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_prefKey) ?? false) await setEnabled(true);
    } catch (_) {}
  }

  Future<void> setEnabled(bool on) async {
    enabled = on;
    _restored = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, on);
    } catch (_) {}
    if (on) {
      await _start();
    } else {
      await _stop();
    }
  }

  Future<void> _start() async {
    if (listening || !NoteInput.devicesAllowed) return;
    error = null;
    try {
      final rec = _rec ??= AudioRecorder();
      // On Android this shows the RECORD_AUDIO permission dialog; on the web
      // the browser's microphone prompt.
      if (!await rec.hasPermission()) {
        error = 'Microphone permission was not granted.';
        enabled = false;
        notifyListeners();
        return;
      }
      final stream = await rec.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _rate,
        numChannels: 1,
        autoGain: false,
        echoCancel: false,
        noiseSuppress: false,
      ));
      _pipe = PitchPipeline(inputRate: _rate.toDouble());
      _sub = stream.listen(_onData, onError: (Object e) {
        error = 'The microphone stopped.';
        _stop();
      });
      listening = true;
    } catch (e) {
      error = 'Could not open the microphone.';
      enabled = false;
    }
    notifyListeners();
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    _sub = null;
    try {
      await _rec?.stop();
    } catch (_) {}
    listening = false;
    note = null;
    hz = 0;
    NoteInput.instance.releaseAll(NoteSource.mic);
    notifyListeners();
  }

  void _onData(Uint8List bytes) {
    final pipe = _pipe;
    if (pipe == null) return;
    final changes = pipe.addPcm16(bytes);
    final hub = NoteInput.instance;
    for (final c in changes) {
      if (c.kind == NoteChangeKind.on) {
        // Ignore the app's own speaker (on-screen key played just now).
        if (hub.playedLocallyWithin(c.midi, const Duration(milliseconds: 1500))) continue;
        hub.noteOn(c.midi, velocity: c.velocity, source: NoteSource.mic);
        note = c.midi;
      } else {
        hub.noteOff(c.midi, source: NoteSource.mic);
        if (note == c.midi) note = null;
      }
    }
    final e = pipe.last;
    hz = e.voiced && e.clarity >= 0.8 ? e.hz : 0;
    clarity = e.clarity;
    level = e.rms;
    final now = DateTime.now();
    if (changes.isNotEmpty || now.difference(_lastUi).inMilliseconds > 80) {
      _lastUi = now;
      notifyListeners();
    }
  }
}
