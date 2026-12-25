import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/audio.dart';
import '../input/midi_input.dart';
import '../input/mic_input.dart';
import '../input/note_input.dart';
import '../app/theme.dart';
import '../lessons/model.dart';

/// A calm on-screen piano keyboard.
///
/// Multi-touch (each pointer tracks its own key), glissando by dragging,
/// mouse support, and computer-keyboard play (A W S E D ... = C C# D D# E ...,
/// Z / X shift the octave). Scrolls horizontally when too narrow.
class PianoKeyboard extends StatefulWidget {
  const PianoKeyboard({
    super.key,
    required this.low,
    required this.high,
    this.marks = const {},
    this.flash = const {},
    this.labels = false,
    this.pressed = const {},
    this.onDown,
    this.onUp,
    this.computerKeys = true,
    this.sound = true,
  });

  /// MIDI range, inclusive; should start and end on white keys.
  final int low, high;
  final Map<int, KeyMark> marks;
  final Map<int, Color> flash;
  final bool labels;
  final Set<int> pressed;
  final void Function(int midi)? onDown;
  final void Function(int midi)? onUp;
  final bool computerKeys;
  final bool sound;

  @override
  State<PianoKeyboard> createState() => _PianoKeyboardState();
}

bool _isBlack(int midi) => const [1, 3, 6, 8, 10].contains(midi % 12);

const _letters = ['C', '', 'D', '', 'E', 'F', '', 'G', '', 'A', '', 'B'];

/// Semitone offset from the base C for each computer key.
final Map<PhysicalKeyboardKey, int> _keyMap = {
  PhysicalKeyboardKey.keyA: 0,
  PhysicalKeyboardKey.keyW: 1,
  PhysicalKeyboardKey.keyS: 2,
  PhysicalKeyboardKey.keyE: 3,
  PhysicalKeyboardKey.keyD: 4,
  PhysicalKeyboardKey.keyF: 5,
  PhysicalKeyboardKey.keyT: 6,
  PhysicalKeyboardKey.keyG: 7,
  PhysicalKeyboardKey.keyY: 8,
  PhysicalKeyboardKey.keyH: 9,
  PhysicalKeyboardKey.keyU: 10,
  PhysicalKeyboardKey.keyJ: 11,
  PhysicalKeyboardKey.keyK: 12,
  PhysicalKeyboardKey.keyO: 13,
  PhysicalKeyboardKey.keyL: 14,
  PhysicalKeyboardKey.keyP: 15,
  PhysicalKeyboardKey.semicolon: 16,
};

const _hintChars = ['A', 'W', 'S', 'E', 'D', 'F', 'T', 'G', 'Y', 'H', 'U', 'J', 'K', 'O', 'L', 'P', ';'];

class _Geometry {
  _Geometry(this.low, this.high, this.whiteW, this.height) {
    var x = 0.0;
    for (var m = low; m <= high; m++) {
      if (!_isBlack(m)) {
        rects[m] = Rect.fromLTWH(x, 0, whiteW, height);
        x += whiteW;
      }
    }
    width = x;
    final bw = whiteW * 0.58;
    final bh = height * 0.62;
    for (var m = low; m <= high; m++) {
      if (!_isBlack(m)) continue;
      final right = rects[m + 1];
      if (right == null) continue;
      // Realistic offsets: groups of 2 lean apart, groups of 3 spread out.
      final shift = switch (m % 12) {
        1 => -0.10,
        3 => 0.10,
        6 => -0.13,
        8 => 0.0,
        _ => 0.13,
      };
      final cx = right.left + shift * whiteW;
      rects[m] = Rect.fromLTWH(cx - bw / 2, 0, bw, bh);
    }
  }

  final int low, high;
  final double whiteW, height;
  late final double width;
  final Map<int, Rect> rects = {};

  int? hit(Offset p) {
    if (p.dy < 0 || p.dy > height) return null;
    for (final e in rects.entries) {
      if (_isBlack(e.key) && e.value.contains(p)) return e.key;
    }
    for (final e in rects.entries) {
      if (!_isBlack(e.key) && e.value.contains(p)) return e.key;
    }
    return null;
  }
}

class _PianoKeyboardState extends State<PianoKeyboard> {
  final _focus = FocusNode(debugLabel: 'PianoKeyboard');
  final _scroll = ScrollController();
  final Map<int, int> _pointers = {}; // pointer -> midi
  final Map<PhysicalKeyboardKey, int> _keysHeld = {}; // key -> midi
  final Map<int, int> _holdCount = {}; // midi -> sources holding it
  late int _base;
  bool _usedKeyboard = false;
  _Geometry? _geo;
  StreamSubscription<NoteEvent>? _external;

  @override
  void initState() {
    super.initState();
    _base = _defaultBase();
    // Real instruments: MIDI and microphone notes act like key presses.
    _external = NoteInput.instance.events.listen(_onExternal);
    MidiInput.instance.start();
    MicInput.instance.restore();
  }

  void _onExternal(NoteEvent e) {
    if (!mounted || !e.source.isExternal) return;
    final sound = e.source == NoteSource.midi && NoteInput.instance.echoMidi;
    if (e.on) {
      _down(e.midi, source: e.source, sound: sound, velocity: e.velocity);
    } else {
      _up(e.midi, source: e.source, sound: sound);
    }
  }

  @override
  void didUpdateWidget(PianoKeyboard old) {
    super.didUpdateWidget(old);
    if (old.low != widget.low || old.high != widget.high) {
      _base = _defaultBase();
    }
    if (!mapEquals(old.marks, widget.marks) || !mapEquals(old.flash, widget.flash)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealMarked());
    }
  }

  @override
  void dispose() {
    _external?.cancel();
    for (final e in _keysHeld.values) {
      NoteInput.instance.noteOff(e, source: NoteSource.computerKeys);
    }
    for (final m in _pointers.values) {
      NoteInput.instance.noteOff(m, source: NoteSource.screen);
    }
    for (final m in _holdCount.keys.toList()) {
      if (widget.sound) PianoAudio.instance.noteOff(m);
    }
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<int> get _cs => [
        for (var m = widget.low; m <= widget.high; m++)
          if (m % 12 == 0) m
      ];

  int _defaultBase() {
    final cs = _cs;
    if (cs.isEmpty) return widget.low - widget.low % 12;
    if (cs.contains(60)) return 60;
    final mid = (widget.low + widget.high) / 2;
    cs.sort((a, b) {
      final d = (a - mid).abs().compareTo((b - mid).abs());
      return d != 0 ? d : (a - 60).abs().compareTo((b - 60).abs());
    });
    return cs.first;
  }

  void _down(int midi,
      {NoteSource source = NoteSource.screen, bool? sound, double velocity = 0.8}) {
    if (!source.isExternal) NoteInput.instance.noteOn(midi, velocity: velocity, source: source);
    final n = _holdCount[midi] ?? 0;
    _holdCount[midi] = n + 1;
    if (n == 0) {
      if (sound ?? widget.sound) {
        PianoAudio.instance.init();
        PianoAudio.instance.noteOn(midi, velocity: velocity);
      }
      widget.onDown?.call(midi);
    }
    setState(() {});
  }

  void _up(int midi, {NoteSource source = NoteSource.screen, bool? sound}) {
    if (!source.isExternal) NoteInput.instance.noteOff(midi, source: source);
    final n = _holdCount[midi] ?? 0;
    if (n <= 1) {
      _holdCount.remove(midi);
      if (n == 1) {
        if (sound ?? widget.sound) PianoAudio.instance.noteOff(midi);
        widget.onUp?.call(midi);
      }
    } else {
      _holdCount[midi] = n - 1;
    }
    setState(() {});
  }

  // Pointer handling ------------------------------------------------------

  void _pointerDown(PointerDownEvent e) {
    if (widget.computerKeys) _focus.requestFocus();
    final m = _geo?.hit(e.localPosition);
    if (m == null) return;
    _pointers[e.pointer] = m;
    _down(m);
  }

  void _pointerMove(PointerMoveEvent e) {
    if (!_pointers.containsKey(e.pointer)) {
      // Mouse hover moves without buttons are not tracked.
      if (e.buttons == 0) return;
    }
    final m = _geo?.hit(e.localPosition);
    final old = _pointers[e.pointer];
    if (m == old) return;
    if (old != null) _up(old);
    if (m != null) {
      _pointers[e.pointer] = m;
      _down(m);
    } else {
      _pointers.remove(e.pointer);
    }
  }

  void _pointerEnd(PointerEvent e) {
    final old = _pointers.remove(e.pointer);
    if (old != null) _up(old);
  }

  // Computer keys ---------------------------------------------------------

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (!widget.computerKeys) return KeyEventResult.ignored;
    final key = e.physicalKey;
    if (e is KeyRepeatEvent) {
      return _keyMap.containsKey(key) ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    if (e is KeyUpEvent) {
      final m = _keysHeld.remove(key);
      if (m != null) {
        _up(m, source: NoteSource.computerKeys);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ctrl = HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed;
    if (ctrl) return KeyEventResult.ignored;
    if (key == PhysicalKeyboardKey.keyZ || key == PhysicalKeyboardKey.keyX) {
      final next = _base + (key == PhysicalKeyboardKey.keyZ ? -12 : 12);
      final cs = _cs;
      final ok = cs.isEmpty ? false : next >= cs.first && next <= cs.last;
      setState(() {
        _usedKeyboard = true;
        if (ok) _base = next;
      });
      return KeyEventResult.handled;
    }
    final off = _keyMap[key];
    if (off == null) return KeyEventResult.ignored;
    if (_keysHeld.containsKey(key)) return KeyEventResult.handled;
    _usedKeyboard = true;
    final m = _base + off;
    if (m < widget.low || m > widget.high) {
      setState(() {});
      return KeyEventResult.handled;
    }
    _keysHeld[key] = m;
    _down(m, source: NoteSource.computerKeys);
    return KeyEventResult.handled;
  }

  // Scrolling -------------------------------------------------------------

  void _revealMarked() {
    final geo = _geo;
    if (!mounted || geo == null || !_scroll.hasClients) return;
    final keys = {...widget.flash.keys, ...widget.marks.keys}
        .where((m) => geo.rects.containsKey(m))
        .toList();
    if (keys.isEmpty) return;
    final left = keys.map((m) => geo.rects[m]!.left).reduce(math.min);
    final right = keys.map((m) => geo.rects[m]!.right).reduce(math.max);
    final view = _scroll.position.viewportDimension;
    final cur = _scroll.offset;
    if (left >= cur && right <= cur + view) return;
    final target = ((left + right) / 2 - view / 2)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  bool get _alwaysHints =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<Palette>() ??
        (Theme.of(context).brightness == Brightness.dark ? Palette.dark : Palette.light);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final whites = [
      for (var m = widget.low; m <= widget.high; m++)
        if (!_isBlack(m)) m
    ].length;
    return LayoutBuilder(builder: (context, c) {
      final avail = c.maxWidth.isFinite ? c.maxWidth : whites * 40.0;
      var whiteW = avail / math.max(1, whites);
      final scrolls = whiteW < 28;
      if (scrolls) whiteW = 34;
      var height = (whiteW * 4.2).clamp(120.0, 220.0);
      if (c.maxHeight.isFinite) height = math.min(height, c.maxHeight);
      final geo = _Geometry(widget.low, widget.high, whiteW, height);
      final firstBuild = _geo == null;
      _geo = geo;
      if (firstBuild && scrolls) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scroll.hasClients) return;
          if (widget.marks.isEmpty && widget.flash.isEmpty) {
            final base = geo.rects[_base];
            if (base != null) {
              final view = _scroll.position.viewportDimension;
              _scroll.jumpTo((base.left - view * 0.2).clamp(0.0, _scroll.position.maxScrollExtent));
            }
          } else {
            _revealMarked();
          }
        });
      }
      final showHints = widget.computerKeys && (_usedKeyboard || _alwaysHints);
      final pressed = {...widget.pressed, ..._holdCount.keys};
      Widget board = Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _pointerDown,
        onPointerMove: _pointerMove,
        onPointerUp: _pointerEnd,
        onPointerCancel: _pointerEnd,
        child: CustomPaint(
          size: Size(geo.width, height),
          painter: _KeysPainter(
            geo: geo,
            palette: palette,
            dark: dark,
            marks: widget.marks,
            flash: widget.flash,
            pressed: pressed,
            labels: widget.labels,
            hintBase: showHints ? _base : null,
          ),
        ),
      );
      if (scrolls) {
        board = SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: board,
        );
      } else {
        board = Center(child: board);
      }
      return Focus(
        focusNode: _focus,
        autofocus: widget.computerKeys,
        canRequestFocus: widget.computerKeys,
        onKeyEvent: _onKey,
        child: SizedBox(height: height, width: c.maxWidth.isFinite ? c.maxWidth : geo.width, child: board),
      );
    });
  }
}

class _KeysPainter extends CustomPainter {
  _KeysPainter({
    required this.geo,
    required this.palette,
    required this.dark,
    required this.marks,
    required this.flash,
    required this.pressed,
    required this.labels,
    required this.hintBase,
  });

  final _Geometry geo;
  final Palette palette;
  final bool dark;
  final Map<int, KeyMark> marks;
  final Map<int, Color> flash;
  final Set<int> pressed;
  final bool labels;
  final int? hintBase;

  Color? _tint(int m) {
    final f = flash[m];
    if (f != null) return f;
    return switch (marks[m]) {
      KeyMark.focus => dark ? palette.amber : palette.sky,
      KeyMark.good => palette.moss,
      KeyMark.hint => palette.amber,
      null => null,
    };
  }

  String? _hint(int m) {
    final b = hintBase;
    if (b == null) return null;
    final off = m - b;
    if (off < 0 || off >= _hintChars.length) return null;
    return _hintChars[off];
  }

  void _text(Canvas canvas, String s, Offset centerBottom, double size, Color color,
      {FontWeight weight = FontWeight.w600}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(fontFamily: 'Nunito', fontSize: size, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centerBottom - Offset(tp.width / 2, tp.height));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = geo.whiteW;
    final r = Radius.circular(math.min(7, w * 0.18));
    // Felt strip behind the keys.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = dark ? const Color(0xFF0E0D0B) : const Color(0xFF3A2F25),
    );
    final ivoryTop = dark ? const Color(0xFFDCD3C0) : const Color(0xFFFFFDF6);
    final ivoryBottom = dark ? const Color(0xFFC6BCA6) : const Color(0xFFF1E8D6);

    for (final e in geo.rects.entries) {
      if (_isBlack(e.key)) continue;
      final m = e.key;
      final down = pressed.contains(m);
      final rect = e.value.deflate(0.6);
      final body = Rect.fromLTRB(rect.left, rect.top, rect.right, rect.bottom - (down ? 1 : 4));
      final rr = RRect.fromRectAndCorners(body, bottomLeft: r, bottomRight: r);
      // Side/bottom edge (key thickness).
      if (!down) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r),
          Paint()..color = dark ? const Color(0xFF948A76) : const Color(0xFFD5C9B0),
        );
      }
      var top = ivoryTop, bottom = ivoryBottom;
      if (down) {
        top = Color.lerp(ivoryTop, ivoryBottom, 0.7)!;
        bottom = Color.lerp(ivoryBottom, Colors.black, 0.08)!;
      }
      final tint = _tint(m);
      if (tint != null) {
        top = Color.lerp(top, tint, 0.28)!;
        bottom = Color.lerp(bottom, tint, 0.55)!;
      }
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ).createShader(body),
      );
      if (down) {
        // Inner shadow at the top when pressed.
        canvas.drawRect(
          Rect.fromLTWH(body.left, 0, body.width, 10),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x33000000), Color(0x00000000)],
            ).createShader(Rect.fromLTWH(body.left, 0, body.width, 10)),
        );
      }
      final labelColor = tint != null
          ? Color.lerp(tint, Colors.black, 0.35)!
          : const Color(0xFF5E5A50);
      final pc = m % 12;
      final baseY = body.bottom - math.max(6, w * 0.18);
      final fs = (w * 0.36).clamp(9.0, 15.0);
      if (labels) {
        _text(canvas, _letters[pc], Offset(body.center.dx, baseY), fs, labelColor,
            weight: FontWeight.w700);
      }
      if (pc == 0) {
        final y = labels ? baseY - fs * 1.35 : baseY;
        _text(canvas, 'C${m ~/ 12 - 1}', Offset(body.center.dx, y), fs * 0.72,
            labelColor.withValues(alpha: 0.5));
      }
      final h = _hint(m);
      if (h != null) {
        _text(canvas, h, Offset(body.center.dx, geo.height * 0.62 + fs * 1.4), fs * 0.7,
            const Color(0xFF948E80).withValues(alpha: 0.75));
      }
    }

    for (final e in geo.rects.entries) {
      if (!_isBlack(e.key)) continue;
      final m = e.key;
      final down = pressed.contains(m);
      final rect = e.value;
      final br = Radius.circular(math.min(4, w * 0.1));
      // Soft shadow on the white keys.
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect.shift(const Offset(1.5, 2)), bottomLeft: br, bottomRight: br),
        Paint()
          ..color = const Color(0x40000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, bottomLeft: br, bottomRight: br),
        Paint()..color = const Color(0xFF15120F),
      );
      final cap = Rect.fromLTRB(
          rect.left + rect.width * 0.1, rect.top, rect.right - rect.width * 0.1, rect.bottom - (down ? 2 : rect.height * 0.08));
      var top = down ? const Color(0xFF231F1A) : const Color(0xFF3B352D);
      var bottom = down ? const Color(0xFF1A1713) : const Color(0xFF221E19);
      final tint = _tint(m);
      if (tint != null) {
        top = Color.lerp(top, tint, 0.65)!;
        bottom = Color.lerp(bottom, tint, 0.45)!;
      }
      canvas.drawRRect(
        RRect.fromRectAndCorners(cap, bottomLeft: br, bottomRight: br),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bottom, top, bottom],
            stops: const [0, 0.85, 1],
          ).createShader(cap),
      );
      // Highlight line.
      canvas.drawLine(
        Offset(cap.left + cap.width * 0.25, cap.top + 4),
        Offset(cap.left + cap.width * 0.25, cap.bottom - 6),
        Paint()
          ..color = Colors.white.withValues(alpha: down ? 0.05 : 0.10)
          ..strokeWidth = math.max(1, cap.width * 0.12)
          ..strokeCap = StrokeCap.round,
      );
      final h = _hint(m);
      if (h != null) {
        _text(canvas, h, Offset(cap.center.dx, cap.bottom - 3), (w * 0.24).clamp(7.0, 11.0),
            Colors.white.withValues(alpha: 0.4));
      }
    }
  }

  @override
  bool shouldRepaint(_KeysPainter o) =>
      o.geo.whiteW != geo.whiteW ||
      o.geo.height != geo.height ||
      o.geo.low != geo.low ||
      o.geo.high != geo.high ||
      o.palette != palette ||
      o.dark != dark ||
      !mapEquals(o.marks, marks) ||
      !mapEquals(o.flash, flash) ||
      !setEquals(o.pressed, pressed) ||
      o.labels != labels ||
      o.hintBase != hintBase;
}
