import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_midi_command/flutter_midi_command.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'note_input.dart';

/// A parsed channel note message.
class MidiNote {
  const MidiNote(this.on, this.midi, this.velocity, this.channel);
  final bool on;
  final int midi;
  final int velocity; // 0..127
  final int channel;
}

/// Parses one complete MIDI message (status + data). Returns null for
/// anything that is not a note on / off. Note-on with velocity 0 is note-off.
MidiNote? parseMidiNote(List<int> data) {
  if (data.length < 3) return null;
  final status = data[0] & 0xF0;
  final ch = data[0] & 0x0F;
  final note = data[1] & 0x7F, vel = data[2] & 0x7F;
  if (status == 0x90) return MidiNote(vel > 0, note, vel, ch);
  if (status == 0x80) return MidiNote(false, note, vel, ch);
  return null;
}

class MidiDeviceStatus {
  const MidiDeviceStatus(this.id, this.name, this.connected);
  final String id, name;
  final bool connected;
}

/// MIDI keyboards over USB (Android) and Web MIDI (browsers). Connects to
/// every input automatically and follows hot-plugging. Bluetooth MIDI is not
/// enabled (no Bluetooth permissions); a BLE keyboard already paired by
/// Android shows up as a normal device.
class MidiInput extends ChangeNotifier {
  MidiInput._();
  static final MidiInput instance = MidiInput._();

  MidiCommand? _cmd;
  StreamSubscription<MidiPacket>? _rx;
  StreamSubscription<MidiSetupChange>? _setup;
  bool _starting = false;

  bool started = false;
  String? error;
  List<MidiDeviceStatus> devices = const [];

  /// Notes received since start (for the settings indicator).
  int? lastNote;

  Future<void> start() async {
    if (started || _starting || !NoteInput.devicesAllowed) return;
    _starting = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      NoteInput.instance.echoMidi = prefs.getBool(_echoKey) ?? false;
    } catch (_) {}
    try {
      final cmd = MidiCommand();
      _cmd = cmd;
      _rx = cmd.onMidiPacketReceived?.listen(_onPacket, onError: (Object e) {});
      _setup = cmd.onMidiSetupChanged?.listen((_) => refresh(), onError: (Object e) {});
      started = true;
      error = null;
      await refresh();
    } catch (e) {
      error = kIsWeb
          ? 'This browser does not allow MIDI here (try Chrome or Edge, and allow MIDI access).'
          : 'MIDI is not available on this device.';
    } finally {
      _starting = false;
      notifyListeners();
    }
  }

  static const _echoKey = 'input.echoMidi';

  Future<void> setEcho(bool on) async {
    NoteInput.instance.echoMidi = on;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_echoKey, on);
    } catch (_) {}
  }

  Future<void> refresh() async {
    final cmd = _cmd;
    if (cmd == null) return;
    try {
      final list = await cmd.devices ?? const <MidiDevice>[];
      for (final d in list) {
        if (d.type == MidiDeviceType.ownVirtual) continue;
        if (!d.connected && d.connectionState != MidiConnectionState.connecting) {
          try {
            await cmd.connectToDevice(d, awaitConnectionTimeout: const Duration(seconds: 5));
          } catch (_) {}
        }
      }
      devices = [
        for (final d in list)
          if (d.type != MidiDeviceType.ownVirtual) MidiDeviceStatus(d.id, d.name, d.connected)
      ];
      if (devices.isEmpty) NoteInput.instance.releaseAll(NoteSource.midi);
      error = null;
    } catch (e) {
      error = 'Could not list MIDI devices.';
    }
    notifyListeners();
  }

  void _onPacket(MidiPacket p) => handleBytes(p.data);

  @visibleForTesting
  void handleBytes(List<int> data) {
    final n = parseMidiNote(data);
    if (n == null) return;
    final hub = NoteInput.instance;
    if (n.on) {
      hub.noteOn(n.midi, velocity: (n.velocity / 127).clamp(0.05, 1.0), source: NoteSource.midi);
      if (lastNote != n.midi) {
        lastNote = n.midi;
        notifyListeners();
      }
    } else {
      hub.noteOff(n.midi, source: NoteSource.midi);
    }
  }

  @override
  void dispose() {
    _rx?.cancel();
    _setup?.cancel();
    super.dispose();
  }
}
