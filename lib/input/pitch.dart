import 'dart:math' as math;
import 'dart:typed_data';

/// Pure-Dart monophonic pitch detection for acoustic pianos (YIN), plus a
/// note tracker that turns frame-by-frame pitch estimates into note-on /
/// note-off events (onset detection, median smoothing, confidence threshold).
///
/// Monophonic: one note at a time. Chords resolve to (usually) one of their
/// notes or to nothing.

/// Lowest and highest notes the detector reports (C2..C7).
const int kMicLowMidi = 36;
const int kMicHighMidi = 96;

double midiToHz(num midi) => 440.0 * math.pow(2, (midi - 69) / 12);
double hzToMidi(double hz) => 69 + 12 * math.log(hz / 440) / math.ln2;

class PitchEstimate {
  const PitchEstimate(this.hz, this.clarity, this.rms);

  /// Fundamental frequency, or 0 when nothing periodic was found.
  final double hz;

  /// 0..1, 1 = perfectly periodic (1 - YIN aperiodicity).
  final double clarity;

  /// Root mean square level of the frame (full scale = 1).
  final double rms;

  bool get voiced => hz > 0;
  double get midi => hzToMidi(hz);

  @override
  String toString() => 'PitchEstimate(${hz.toStringAsFixed(1)} Hz, clarity ${clarity.toStringAsFixed(2)})';
}

/// YIN (de Cheveigne & Kawahara 2002) with parabolic interpolation.
class Yin {
  Yin({required this.sampleRate, this.minHz = 60, this.maxHz = 2200, this.threshold = 0.15});

  final double sampleRate;
  final double minHz, maxHz;
  final double threshold;

  /// Frame length needed for the lowest frequency.
  int get frameSize {
    final maxTau = (sampleRate / minHz).ceil();
    var n = 256;
    while (n < maxTau * 2 + 64) {
      n *= 2;
    }
    return n;
  }

  PitchEstimate detect(List<double> frame) {
    final n = frame.length;
    var sum = 0.0;
    for (final s in frame) {
      sum += s * s;
    }
    final rms = math.sqrt(sum / math.max(1, n));
    final maxTau = math.min((sampleRate / minHz).ceil(), n ~/ 2);
    final minTau = math.max(2, (sampleRate / maxHz).floor());
    final w = n - maxTau;
    if (rms < 1e-5 || w <= 0) return PitchEstimate(0, 0, rms);

    final d = Float64List(maxTau + 1);
    for (var tau = 1; tau <= maxTau; tau++) {
      var acc = 0.0;
      for (var i = 0; i < w; i++) {
        final diff = frame[i] - frame[i + tau];
        acc += diff * diff;
      }
      d[tau] = acc;
    }
    // Cumulative mean normalised difference.
    d[0] = 1;
    var running = 0.0;
    for (var tau = 1; tau <= maxTau; tau++) {
      running += d[tau];
      d[tau] = running == 0 ? 1 : d[tau] * tau / running;
    }

    var best = -1;
    for (var tau = minTau; tau < maxTau; tau++) {
      if (d[tau] < threshold) {
        while (tau + 1 < maxTau && d[tau + 1] < d[tau]) {
          tau++;
        }
        best = tau;
        break;
      }
    }
    if (best < 0) {
      // No dip under the threshold: take the global minimum but report its
      // (low) clarity so the tracker can reject it.
      var minV = double.infinity;
      for (var tau = minTau; tau < maxTau; tau++) {
        if (d[tau] < minV) {
          minV = d[tau];
          best = tau;
        }
      }
      if (best < 0) return PitchEstimate(0, 0, rms);
    }
    // Octave check: at high pitches the period is only a few samples and
    // the first dip can miss the threshold; accept a clear dip at half the
    // lag if there is one.
    while (best ~/ 2 >= minTau) {
      final h = best / 2;
      var hb = -1;
      var hv = double.infinity;
      for (var t = (h - 1).floor(); t <= (h + 1).ceil(); t++) {
        if (t >= minTau && t < maxTau && d[t] < hv) {
          hv = d[t];
          hb = t;
        }
      }
      if (hb < 0 || hv > 0.3) break;
      best = hb;
    }
    var tauF = best.toDouble();
    if (best > 1 && best < maxTau) {
      final a = d[best - 1], b = d[best], c = d[best + 1];
      final den = a - 2 * b + c;
      if (den.abs() > 1e-12) tauF = best + 0.5 * (a - c) / den;
    }
    final clarity = (1 - d[best]).clamp(0.0, 1.0);
    return PitchEstimate(sampleRate / tauF, clarity, rms);
  }
}

enum NoteChangeKind { on, off }

class NoteChange {
  const NoteChange(this.kind, this.midi, {this.velocity = 0.8});
  final NoteChangeKind kind;
  final int midi;
  final double velocity;

  @override
  String toString() => '${kind.name}($midi)';
}

/// Turns per-frame [PitchEstimate]s into note events.
class NoteTracker {
  NoteTracker({
    this.minClarity = 0.80,
    this.silenceRms = 0.008,
    this.stableFrames = 3,
    this.medianWindow = 5,
    this.onsetRatio = 1.8,
    this.releaseFrames = 4,
  });

  final double minClarity;
  final double silenceRms;
  final int stableFrames;
  final int medianWindow;

  /// Level jump (vs. the recent minimum) that counts as a new strike.
  final double onsetRatio;

  /// Unvoiced/quiet frames before a sounding note is released.
  final int releaseFrames;

  final List<int> _recent = []; // rounded midi or -1
  final List<double> _levels = [];
  int? _current;
  int? _candidate;
  int _candidateCount = 0;
  int _unvoiced = 0;
  bool _onsetPending = true;
  int _sinceOnset = 1000;
  double _peakSinceOn = 0;

  int? get current => _current;

  void reset() {
    _recent.clear();
    _levels.clear();
    _current = null;
    _candidate = null;
    _candidateCount = 0;
    _unvoiced = 0;
    _onsetPending = true;
  }

  List<NoteChange> add(PitchEstimate e) {
    final out = <NoteChange>[];
    // Onset: level rises sharply relative to the recent minimum.
    final recentMin = _levels.isEmpty ? 0.0 : _levels.reduce(math.min);
    _sinceOnset++;
    // Refractory period: one attack spans several overlapping frames.
    final onset =
        _sinceOnset > 8 && e.rms > silenceRms * 1.5 && e.rms > recentMin * onsetRatio;
    _levels.add(e.rms);
    if (_levels.length > 6) _levels.removeAt(0);
    if (onset) {
      _sinceOnset = 0;
      _onsetPending = true;
      _recent.clear();
    }

    final good = e.voiced && e.rms >= silenceRms && e.clarity >= minClarity;
    int value = -1;
    if (good) {
      final m = e.midi.round();
      if (m >= kMicLowMidi && m <= kMicHighMidi) value = m;
    }
    _recent.add(value);
    if (_recent.length > medianWindow) _recent.removeAt(0);
    final median = _median(_recent);

    if (median < 0 || value < 0) {
      _unvoiced++;
      if (_current != null && (_unvoiced >= releaseFrames || e.rms < silenceRms * 0.5)) {
        out.add(NoteChange(NoteChangeKind.off, _current!));
        _current = null;
        _onsetPending = true;
      }
      _candidate = null;
      _candidateCount = 0;
      return out;
    }
    _unvoiced = 0;
    if (_current != null) _peakSinceOn = math.max(_peakSinceOn, e.rms);

    if (median == _candidate) {
      _candidateCount++;
    } else {
      _candidate = median;
      _candidateCount = 1;
    }
    final stable = _candidateCount >= stableFrames;
    final changed = median != _current;
    if (stable && (changed || _onsetPending)) {
      // A re-strike of the same note needs a real onset; a different pitch
      // is a new note even when legato.
      if (_current != null) out.add(NoteChange(NoteChangeKind.off, _current!));
      _current = median;
      _onsetPending = false;
      _peakSinceOn = e.rms;
      final vel = (0.3 + math.sqrt(e.rms) * 1.6).clamp(0.2, 1.0);
      out.add(NoteChange(NoteChangeKind.on, median, velocity: vel));
    }
    return out;
  }

  static int _median(List<int> xs) {
    final s = [...xs]..sort();
    return s[s.length ~/ 2];
  }
}

/// Feeds raw samples (any rate), decimates to ~22 kHz, frames them with a
/// hop, runs [Yin] and [NoteTracker].
class PitchPipeline {
  PitchPipeline({required double inputRate, NoteTracker? tracker})
      : _decim = math.max(1, (inputRate / 22050).round()),
        tracker = tracker ?? NoteTracker() {
    yin = Yin(sampleRate: inputRate / _decim, minHz: 60, maxHz: 2600);
    _frame = Float64List(yin.frameSize);
    _hop = _frame.length ~/ 4;
  }

  final int _decim;
  final NoteTracker tracker;
  late final Yin yin;
  late final Float64List _frame;
  late final int _hop;
  int _filled = 0;
  double _acc = 0;
  int _accN = 0;

  /// Last estimate (for the tuning display).
  PitchEstimate last = const PitchEstimate(0, 0, 0);

  double get frameSeconds => _frame.length / yin.sampleRate;

  List<NoteChange> addSamples(List<double> samples) {
    final out = <NoteChange>[];
    for (final s in samples) {
      _acc += s;
      if (++_accN < _decim) continue;
      final v = _acc / _decim;
      _acc = 0;
      _accN = 0;
      _frame[_filled++] = v;
      if (_filled == _frame.length) {
        last = yin.detect(_frame);
        out.addAll(tracker.add(last));
        // Slide by one hop.
        _frame.setRange(0, _frame.length - _hop, _frame, _hop);
        _filled = _frame.length - _hop;
      }
    }
    return out;
  }

  int? _carry;

  /// Little-endian signed 16-bit PCM, mono. Handles odd-length chunks.
  List<NoteChange> addPcm16(Uint8List bytes) {
    final samples = <double>[];
    var i = 0;
    if (_carry != null && bytes.isNotEmpty) {
      samples.add(_s16(_carry!, bytes[0]));
      _carry = null;
      i = 1;
    }
    for (; i + 1 < bytes.length; i += 2) {
      samples.add(_s16(bytes[i], bytes[i + 1]));
    }
    if (i < bytes.length) _carry = bytes[i];
    return addSamples(samples);
  }

  static double _s16(int lo, int hi) {
    var v = lo | (hi << 8);
    if (v >= 0x8000) v -= 0x10000;
    return v / 32768.0;
  }
}

/// Cents from the nearest equal-tempered note (A4 = 440).
double centsOff(double hz) {
  final m = hzToMidi(hz);
  return (m - m.round()) * 100;
}
