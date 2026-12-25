import 'dart:async';

import 'package:flutter/widgets.dart';

/// Where a note came from.
enum NoteSource { screen, computerKeys, midi, mic }

extension NoteSourceX on NoteSource {
  /// Notes from a real instrument (not from this app's own keyboard widget).
  bool get isExternal => this == NoteSource.midi || this == NoteSource.mic;
}

@immutable
class NoteEvent {
  const NoteEvent({required this.on, required this.midi, this.velocity = 0.8, required this.source});
  final bool on;
  final int midi;
  final double velocity;
  final NoteSource source;

  @override
  String toString() => 'NoteEvent(${on ? 'on' : 'off'} $midi ${source.name})';
}

/// Hub for every note the learner plays: on-screen keyboard, computer
/// keyboard, MIDI devices and the microphone.
///
/// [PianoKeyboard] publishes its own presses here and forwards external
/// (MIDI / mic) notes to its `onDown` / `onUp`, so exercises work with a real
/// piano unchanged.
class NoteInput extends ChangeNotifier {
  NoteInput._();
  static final NoteInput instance = NoteInput._();

  /// Set to false to stop the keyboard widget from starting MIDI / mic
  /// automatically (tests disable it implicitly; see [devicesAllowed]).
  static bool autoStartDevices = true;

  /// True outside `flutter test` (the test binding is not a
  /// WidgetsFlutterBinding), so plugins are never touched in tests.
  static bool get devicesAllowed {
    if (!autoStartDevices) return false;
    try {
      return WidgetsBinding.instance is WidgetsFlutterBinding;
    } catch (_) {
      return false;
    }
  }

  final _events = StreamController<NoteEvent>.broadcast();
  final Map<int, Set<NoteSource>> _held = {};
  final Map<int, DateTime> _localOnAt = {};

  /// Play the app's piano sound for MIDI notes (off for digital pianos that
  /// sound themselves; on for silent controllers).
  bool echoMidi = false;

  Stream<NoteEvent> get events => _events.stream;

  /// Notes currently held by any source.
  Set<int> get held => _held.keys.toSet();

  /// Notes currently held by an external instrument.
  Set<int> get externallyHeld => {
        for (final e in _held.entries)
          if (e.value.any((s) => s.isExternal)) e.key
      };

  NoteEvent? lastEvent;

  void noteOn(int midi, {double velocity = 0.8, required NoteSource source}) {
    final set = _held.putIfAbsent(midi, () => <NoteSource>{});
    if (set.contains(source) && source.isExternal) {
      // Repeated note-on without off (e.g. MIDI re-strike): emit off first.
      _emit(NoteEvent(on: false, midi: midi, source: source));
    }
    set.add(source);
    if (!source.isExternal) _localOnAt[midi] = DateTime.now();
    _emit(NoteEvent(on: true, midi: midi, velocity: velocity, source: source));
  }

  void noteOff(int midi, {required NoteSource source}) {
    final set = _held[midi];
    if (set == null || !set.remove(source)) return;
    if (set.isEmpty) _held.remove(midi);
    _emit(NoteEvent(on: false, midi: midi, source: source));
  }

  /// Releases every note held by [source] (device unplugged, mic stopped).
  void releaseAll(NoteSource source) {
    for (final m in _held.keys.toList()) {
      if (_held[m]!.contains(source)) noteOff(m, source: source);
    }
  }

  /// Whether this app itself sounded [midi] within [window]; used by the mic
  /// to avoid hearing the app's own speaker as a played note.
  bool playedLocallyWithin(int midi, Duration window) {
    final t = _localOnAt[midi];
    return t != null && DateTime.now().difference(t) < window;
  }

  void _emit(NoteEvent e) {
    lastEvent = e;
    _events.add(e);
    notifyListeners();
  }

  @visibleForTesting
  void resetForTest() {
    _held.clear();
    _localOnAt.clear();
    lastEvent = null;
    echoMidi = false;
  }
}
