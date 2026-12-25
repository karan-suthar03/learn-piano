import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../music/notation.dart';
import '../music/theory.dart';

// Music engraving with the SMuFL font Bravura. All measurements below are in
// staff spaces (sp): the distance between two staff lines. A staff position
// is counted in half spaces above the bottom line (0 = bottom line, 8 = top).

/// Diatonic step of the bottom staff line: E4 for treble, G2 for bass.
int bottomLineStep(Clef clef) => clef == Clef.bass ? 18 : 30;

/// On a grand staff, does [p] go on the treble staff? (C4 and above.)
bool onTrebleStaff(Pitch p) => p.step >= 28;

/// Half spaces above the bottom line of the staff the pitch is drawn on
/// (for [Clef.grand] the treble or bass staff, see [onTrebleStaff]).
int staffPosition(Pitch p, Clef clef) {
  final c = clef == Clef.grand ? (onTrebleStaff(p) ? Clef.treble : Clef.bass) : clef;
  return p.step - bottomLineStep(c);
}

/// Key signature glyph positions for a single clef ([Clef.treble] or
/// [Clef.bass]), in the standard order.
List<int> keySignaturePositions(int count, Clef clef) {
  const sharps = [8, 5, 9, 6, 3, 7, 4];
  const flats = [4, 7, 3, 6, 2, 5, 1];
  final base = count >= 0 ? sharps.sublist(0, count) : flats.sublist(0, -count);
  final shift = clef == Clef.bass ? -2 : 0;
  return [for (final p in base) p + shift];
}

/// Stem up? Uses the farthest note from the middle line; middle line goes down.
bool stemUp(List<int> positions) {
  final top = positions.reduce(math.max), bottom = positions.reduce(math.min);
  return (top - 4) < (4 - bottom) || (top - 4 == 4 - bottom && top < 4);
}

/// Which accidental (if any) to print for each event's pitches, taking the
/// key signature and earlier accidentals in the same bar into account.
/// Returns, per event, a list parallel to `pitches` (null = none).
List<List<int?>> accidentalsToShow(Staff staff) {
  final keyCount = staff.keySignature == null ? 0 : keySignatureCount(staff.keySignature!);
  final keyAcc = <int, int>{
    for (final l in keySignatureLetters(keyCount)) l: keyCount > 0 ? 1 : -1,
  };
  final bar = staff.beatsPerBar;
  var state = <int, int>{};
  var beats = 0.0;
  final out = <List<int?>>[];
  for (final e in staff.events) {
    if (bar != null && beats >= bar - 1e-6) {
      beats -= bar * (beats / bar + 1e-6).floor();
      state = {};
    }
    out.add([
      for (final p in e.pitches)
        () {
          final current = state[p.step] ?? keyAcc[p.letter] ?? 0;
          if (current == p.accidental) return null;
          state[p.step] = p.accidental;
          return p.accidental;
        }(),
    ]);
    beats += e.beats;
  }
  return out;
}

/// SMuFL glyph for a dynamic mark.
int dynamicGlyph(String d) => switch (d) {
      'pp' => 0xE52B,
      'p' => 0xE520,
      'mp' => 0xE52C,
      'mf' => 0xE52D,
      'f' => 0xE522,
      'ff' => 0xE52F,
      _ => throw FormatException('Unknown dynamic $d'),
    };

/// Indexes of events where a dynamic mark is drawn (only when it changes).
List<int> dynamicMarks(List<StaffEvent> events) {
  String? cur;
  final out = <int>[];
  for (var i = 0; i < events.length; i++) {
    final d = events[i].dynamic;
    if (d != null && d != cur) {
      out.add(i);
      cur = d;
    }
  }
  return out;
}

/// Triplet groups (event indexes): consecutive triplet events adding up to
/// three of the first one's length.
List<List<int>> tripletGroups(List<StaffEvent> events) {
  final out = <List<int>>[];
  var cur = <int>[];
  var sum = 0.0, target = 0.0;
  for (var i = 0; i < events.length; i++) {
    final e = events[i];
    if (!e.triplet) {
      cur = [];
      sum = 0;
      continue;
    }
    if (cur.isEmpty) target = e.beats * 3;
    cur.add(i);
    sum += e.beats;
    if (sum >= target - 1e-6) {
      out.add(cur);
      cur = [];
      sum = 0;
    }
  }
  return out;
}

class StaffView extends StatelessWidget {
  const StaffView({
    super.key,
    required this.staff,
    this.cursor,
    this.eventColors = const {},
    this.letterNames = false,
    this.height = 140,
  });

  final Staff staff;
  final int? cursor;
  final Map<int, Color> eventColors;
  final bool letterNames;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<Palette>() ?? Palette.light;
    return LayoutBuilder(builder: (context, c) {
      final width = c.maxWidth.isFinite ? c.maxWidth : 600.0;
      final layout = StaffLayout(staff, letterNames: letterNames, width: width, height: height);
      return SizedBox(
        width: width,
        height: layout.totalHeight,
        child: CustomPaint(
          painter: _StaffPainter(
            layout: layout,
            palette: palette,
            cursor: cursor,
            eventColors: eventColors,
            letterNames: letterNames,
            textStyle: DefaultTextStyle.of(context).style,
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------- layout

const _headW = 1.18;
const _wholeW = 1.69;
const _stemLen = 3.5;

double _accWidth(int a) => switch (a) { -2 => 1.6, -1 => 0.95, 0 => 0.75, 1 => 1.0, _ => 1.0 };

/// One stack of notes of an event on one staff.
class _Group {
  _Group(this.staffIndex);
  final int staffIndex;
  final positions = <int>[];
  final accs = <int?>[];
  final pitches = <Pitch>[];
  late bool up;
  late List<int> side; // -1 left of the column, 0 normal, 1 right
  late List<int> accColumn;
  double accLeft = 0; // width of accidentals in front, sp
}

class _Event {
  _Event(this.index, this.event);
  final int index;
  final StaffEvent event;
  final groups = <_Group>[];
  double pre = 0, head = _headW, post = 0, space = 0;
  bool barAfter = false;
  int? beamGroup;
  // Set per system:
  double x = 0; // notehead column left edge, sp
}

class _System {
  _System(this.first, this.last, this.showTime);
  final int first, last; // inclusive
  final bool showTime;
  double scale = 1; // stretch of spacing
  double top = 0; // px
}

/// Pure layout: positions and sizes; the painter only draws.
class StaffLayout {
  StaffLayout(this.staff, {required this.letterNames, required this.width, required this.height}) {
    _build();
  }

  final Staff staff;
  final bool letterNames;
  final double width, height;

  late final int staffCount = staff.clef == Clef.grand ? 2 : 1;
  late final int keyCount = staff.keySignature == null ? 0 : keySignatureCount(staff.keySignature!);
  final events = <_Event>[];
  final systems = <_System>[];
  late double sp;
  late double totalHeight;
  // Vertical layout in sp, relative to the system top.
  late double aboveTop, gap, below;
  late double systemHeightSp;

  Clef clefOf(int staffIndex) =>
      staff.clef == Clef.grand ? (staffIndex == 0 ? Clef.treble : Clef.bass) : staff.clef;

  double headerWidth(bool withTime) {
    var w = staff.clef == Clef.grand ? 2.0 : 0.6;
    w += 2.9 + 0.6;
    if (keyCount != 0) w += keyCount.abs() * (keyCount > 0 ? 1.0 : 0.95) + 0.6;
    if (withTime && staff.time != null) w += _timeWidth() + 0.9;
    return w + 0.6;
  }

  double _timeWidth() {
    final parts = staff.time!.split('/');
    return parts.map((s) => s.length * 1.8).reduce(math.max);
  }

  void _build() {
    final accs = accidentalsToShow(staff);
    final bar = staff.beatsPerBar;
    var beats = 0.0;
    double hi = 8, lo = 0; // extents in positions on staff 0 / last staff
    double innerLow = 0, innerHigh = 8; // treble low, bass high (grand)
    for (var i = 0; i < staff.events.length; i++) {
      final e = staff.events[i];
      final ev = _Event(i, e);
      if (e.isRest) {
        ev.groups.add(_Group(0));
      } else {
        for (var s = 0; s < staffCount; s++) {
          final g = _Group(s);
          for (var j = 0; j < e.pitches.length; j++) {
            final p = e.pitches[j];
            final onS = staffCount == 1 || (onTrebleStaff(p) == (s == 0));
            if (!onS) continue;
            g.pitches.add(p);
            g.positions.add(staffPosition(p, staff.clef));
            g.accs.add(accs[i][j]);
          }
          if (g.positions.isNotEmpty) ev.groups.add(g);
        }
      }
      ev.head = e.base == 'w' ? _wholeW : _headW;
      for (final g in ev.groups) {
        if (g.positions.isEmpty) continue;
        _arrange(g, ev.head);
        final hasLeft = g.side.contains(-1);
        final hasRight = g.side.contains(1);
        ev.pre = math.max(ev.pre, g.accLeft + (hasLeft ? ev.head : 0));
        var post = hasRight ? ev.head : 0.0;
        if (g.up && (e.base == '8' || e.base == '16')) post = math.max(post, 1.0);
        ev.post = math.max(ev.post, post);
        final top = g.positions.reduce(math.max).toDouble();
        final bottom = g.positions.reduce(math.min).toDouble();
        final stemTop = e.base == 'w' ? top : (g.up ? math.max(top, bottom + 7) : top);
        final stemBot = e.base == 'w' ? bottom : (g.up ? bottom : math.min(bottom, top - 7));
        if (g.staffIndex == 0) hi = math.max(hi, stemTop);
        if (g.staffIndex == staffCount - 1) lo = math.min(lo, stemBot);
        if (staffCount == 2) {
          if (g.staffIndex == 0) innerLow = math.min(innerLow, stemBot);
          if (g.staffIndex == 1) innerHigh = math.max(innerHigh, stemTop);
        }
      }
      if (e.dotted) ev.post += 0.9;
      // Duration-based space, roughly logarithmic like real engraving.
      ev.space = 1.0 + 1.25 * (math.log(e.beats / 0.25) / math.ln2);
      if (e.isRest) ev.head = switch (e.base) { 'w' || 'h' => 1.2, 'q' => 1.1, _ => 1.1 };
      beats += e.beats;
      if (bar != null && (beats / bar - (beats / bar).roundToDouble()).abs() < 1e-6 &&
          i < staff.events.length - 1) {
        ev.barAfter = true;
      }
      events.add(ev);
    }
    _beams();
    triplets = tripletGroups(staff.events);
    dynamics = dynamicMarks(staff.events);
    final arts = staff.events.any((e) => e.staccato || e.accent);

    aboveTop = math.max(2.2, (hi - 8) / 2 + 1.0) + (triplets.isNotEmpty ? 1.6 : 0) + (arts ? 0.8 : 0);
    below = math.max(2.2, -lo / 2 + 1.0) + (letterNames ? 1.6 : 0) + (dynamics.isNotEmpty ? 2.6 : 0) +
        (arts ? 0.8 : 0);
    gap = staffCount == 2 ? math.max(3.6, -innerLow / 2 + (innerHigh - 8) / 2 + 1.5) : 0;
    systemHeightSp = aboveTop + 4 + (staffCount == 2 ? gap + 4 : 0) + below;
    final spH = height / systemHeightSp;

    double eventsWidth(int a, int b) {
      var w = 0.0;
      for (var i = a; i <= b; i++) {
        w += _evWidth(events[i]);
      }
      return w;
    }

    const endPad = 1.2;
    final allW = headerWidth(true) + (events.isEmpty ? 0 : eventsWidth(0, events.length - 1)) + endPad;
    final spW = width / allW;
    if (events.isEmpty || spW >= spH * 0.7) {
      sp = math.min(spH, spW);
      systems.add(_System(0, events.length - 1, true));
    } else {
      // Wrap at barlines (or anywhere without a time signature).
      sp = spH * 0.75;
      final avail = width / sp;
      var start = 0;
      while (start < events.length) {
        var w = headerWidth(start == 0) + endPad;
        var end = start, lastBreak = -1;
        for (var i = start; i < events.length; i++) {
          final ew = _evWidth(events[i]);
          if (w + ew > avail && i > start) break;
          w += ew;
          end = i;
          if (events[i].barAfter || staff.time == null) lastBreak = i;
        }
        if (end < events.length - 1 && lastBreak >= start) end = lastBreak;
        systems.add(_System(start, end, start == 0));
        start = end + 1;
      }
    }
    final sysPx = systemHeightSp * sp;
    final singleH = math.max(height, sysPx);
    for (var s = 0; s < systems.length; s++) {
      final sys = systems[s];
      sys.top = s * (sysPx + (systems.length > 1 ? sp * 1.0 : 0)) + (singleH - sysPx) / 2;
      // Justify.
      final used = headerWidth(sys.showTime) + eventsWidth(sys.first, sys.last) + endPad;
      final extra = width / sp - used;
      var spaceSum = 0.0;
      for (var i = sys.first; i <= sys.last; i++) {
        spaceSum += events[i].space;
      }
      sys.scale = spaceSum > 0 ? math.max(0.0, extra / spaceSum) : 0;
      var x = headerWidth(sys.showTime);
      for (var i = sys.first; i <= sys.last; i++) {
        final ev = events[i];
        final slot = _evWidth(ev) + ev.space * sys.scale;
        final free = ev.space * (1 + sys.scale) - 0.8;
        ev.x = x + ev.pre + 0.4 + math.min(free * 0.3, 3.0) * (sys.scale > 0 ? 1 : 0) * 0.5;
        x += slot;
      }
    }
    totalHeight = systems.length <= 1
        ? singleH
        : systems.length * sysPx + (systems.length - 1) * sp;
  }

  double _evWidth(_Event e) => e.pre + e.head + e.post + e.space + 0.4;

  /// Stem direction, seconds displacement and accidental columns.
  void _arrange(_Group g, double headW) {
    // Sort by position ascending, keeping parallel lists in step.
    final idx = List.generate(g.positions.length, (i) => i)
      ..sort((a, b) => g.positions[a].compareTo(g.positions[b]));
    final pos = [for (final i in idx) g.positions[i]];
    final acc = [for (final i in idx) g.accs[i]];
    final pit = [for (final i in idx) g.pitches[i]];
    g.positions..clear()..addAll(pos);
    g.accs..clear()..addAll(acc);
    g.pitches..clear()..addAll(pit);
    g.up = stemUp(pos);
    final side = List.filled(pos.length, 0);
    if (g.up) {
      for (var i = 1; i < pos.length; i++) {
        if (pos[i] - pos[i - 1] == 1 && side[i - 1] == 0) side[i] = 1;
      }
    } else {
      for (var i = pos.length - 2; i >= 0; i--) {
        if (pos[i + 1] - pos[i] == 1 && side[i + 1] == 0) side[i] = -1;
      }
    }
    g.side = side;
    // Accidental columns, from the top note down.
    final col = List.filled(pos.length, -1);
    final colWidths = <double>[];
    final colPositions = <List<int>>[];
    for (var i = pos.length - 1; i >= 0; i--) {
      final a = acc[i];
      if (a == null) continue;
      var c = 0;
      while (c < colPositions.length && colPositions[c].any((p) => (p - pos[i]).abs() < 6)) {
        c++;
      }
      if (c == colPositions.length) {
        colPositions.add([]);
        colWidths.add(0);
      }
      colPositions[c].add(pos[i]);
      colWidths[c] = math.max(colWidths[c], _accWidth(a));
      col[i] = c;
    }
    g.accColumn = col;
    g.accLeft = colWidths.isEmpty ? 0 : colWidths.fold(0.0, (s, w) => s + w + 0.2) + 0.1;
    _colWidths[g] = colWidths;
  }

  final _colWidths = <_Group, List<double>>{};

  /// Left offset (sp, from the notehead column) of an accidental.
  double _accidentalX(_Group g, int i) {
    final widths = _colWidths[g]!;
    var x = g.side.contains(-1) ? -_headW : 0.0;
    x -= 0.25;
    for (var c = 0; c <= g.accColumn[i]; c++) {
      x -= widths[c] + (c > 0 ? 0.2 : 0);
    }
    return x;
  }

  final beams = <List<int>>[];
  List<List<int>> triplets = const [];
  List<int> dynamics = const [];

  void _beams() {
    final bar = staff.beatsPerBar;
    final beatLen = staff.time != null && staff.time!.endsWith('/8') && (bar! * 2) % 3 == 0 ? 1.5 : 1.0;
    var t = 0.0;
    List<int> cur = [];
    double? curBeat;
    int? curStaff;
    void flush() {
      if (cur.length >= 2) {
        beams.add(cur);
        for (final i in cur) {
          events[i].beamGroup = beams.length - 1;
        }
      }
      cur = [];
    }

    for (final ev in events) {
      final e = ev.event;
      final beamable = !e.isRest && (e.base == '8' || e.base == '16') && ev.groups.length == 1;
      final beat = (t / beatLen + 1e-6).floorToDouble();
      if (beamable && cur.isNotEmpty && beat == curBeat && ev.groups.first.staffIndex == curStaff &&
          !events[cur.last].barAfter) {
        cur.add(ev.index);
      } else {
        flush();
        if (beamable) {
          cur = [ev.index];
          curBeat = beat;
          curStaff = ev.groups.first.staffIndex;
        }
      }
      t += e.beats;
      final end = ((t / beatLen) + 1e-6).floorToDouble();
      if (end != beat && cur.isNotEmpty) flush();
    }
    flush();
    // Common stem direction per beam.
    for (final b in beams) {
      final all = [for (final i in b) ...events[i].groups.first.positions];
      final up = stemUp(all);
      for (final i in b) {
        final g = events[i].groups.first;
        if (g.up != up) {
          final pos = List.of(g.positions);
          final acc = List.of(g.accs);
          g.up = up;
          // Redo seconds for the forced direction.
          final side = List.filled(pos.length, 0);
          if (up) {
            for (var k = 1; k < pos.length; k++) {
              if (pos[k] - pos[k - 1] == 1 && side[k - 1] == 0) side[k] = 1;
            }
          } else {
            for (var k = pos.length - 2; k >= 0; k--) {
              if (pos[k + 1] - pos[k] == 1 && side[k + 1] == 0) side[k] = -1;
            }
          }
          g.side = side;
          assert(acc.length == pos.length);
        }
        events[i].post = up ? (g.side.contains(1) ? _headW : 0) : 0;
        if (events[i].event.dotted) events[i].post += 0.9;
      }
    }
  }

  /// Top line y (px) of staff [staffIndex] in [system].
  double staffTop(int system, int staffIndex) =>
      systems[system].top + (aboveTop + staffIndex * (4 + gap)) * sp;

  double y(int system, int staffIndex, num position) =>
      staffTop(system, staffIndex) + (8 - position) / 2 * sp;
}

// ---------------------------------------------------------------- painting

class _StaffPainter extends CustomPainter {
  _StaffPainter({
    required this.layout,
    required this.palette,
    required this.cursor,
    required this.eventColors,
    required this.letterNames,
    required this.textStyle,
  });

  final StaffLayout layout;
  final Palette palette;
  final int? cursor;
  final Map<int, Color> eventColors;
  final bool letterNames;
  final TextStyle textStyle;

  double get sp => layout.sp;
  final _cache = <String, TextPainter>{};

  void glyph(Canvas c, int code, double x, double y, Color color, {double scale = 1}) {
    final key = '$code-${color.toARGB32()}-$scale';
    final tp = _cache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: String.fromCharCode(code),
          style: TextStyle(fontFamily: 'Bravura', fontSize: 4 * sp * scale, color: color, height: 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(c, Offset(x, y - base));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ink = palette.ink;
    final line = Paint()
      ..color = ink
      ..strokeWidth = 0.13 * sp;
    for (var s = 0; s < layout.systems.length; s++) {
      final sys = layout.systems[s];
      final left = (layout.staffCount == 2 ? 1.4 : 0.0) * sp;
      final right = size.width - 0.1 * sp;
      // Cursor band behind.
      for (var i = sys.first; i <= sys.last; i++) {
        if (i != cursor) continue;
        final ev = layout.events[i];
        final cx = (ev.x + ev.head / 2) * sp;
        final top = layout.staffTop(s, 0) - 1.5 * sp;
        final bottom = layout.staffTop(s, layout.staffCount - 1) + 5.5 * sp + (letterNames ? 1.6 * sp : 0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(cx - (ev.head / 2 + ev.pre + 0.6) * sp, top, cx + (ev.head / 2 + 0.9 + ev.post) * sp, bottom),
            Radius.circular(sp * 0.8),
          ),
          Paint()..color = palette.sky.withValues(alpha: 0.16),
        );
      }
      for (var st = 0; st < layout.staffCount; st++) {
        for (var l = 0; l < 5; l++) {
          final yy = layout.y(s, st, l * 2);
          canvas.drawLine(Offset(left, yy), Offset(right, yy), line);
        }
      }
      final top = layout.staffTop(s, 0);
      final bottom = layout.y(s, layout.staffCount - 1, 0);
      final thin = Paint()
        ..color = ink
        ..strokeWidth = 0.16 * sp;
      // System start line + brace.
      if (layout.staffCount == 2) {
        canvas.drawLine(Offset(left, top), Offset(left, bottom), thin);
        _brace(canvas, left - 1.25 * sp, top, bottom, ink);
      }
      _header(canvas, s, sys, left, ink);
      for (var i = sys.first; i <= sys.last; i++) {
        final ev = layout.events[i];
        final color = eventColors[i] ?? (i == cursor ? palette.sky : ink);
        _event(canvas, s, ev, color);
        if (ev.barAfter && i < sys.last) {
          final next = layout.events[i + 1];
          final bx = (ev.x + ev.head + ev.post + (next.x - next.pre - ev.x - ev.head - ev.post) * 0.5) * sp;
          canvas.drawLine(Offset(bx, top), Offset(bx, bottom), thin);
        }
      }
      for (final b in layout.beams) {
        if (b.first >= sys.first && b.last <= sys.last) _beam(canvas, s, b);
      }
      _extras(canvas, s, sys, size, ink);
      // End of system.
      final isLast = s == layout.systems.length - 1;
      if (isLast && layout.staff.time != null) {
        final thick = 0.5 * sp;
        canvas.drawRect(Rect.fromLTRB(right - thick, top, right, bottom), Paint()..color = ink);
        final tx = right - thick - 0.4 * sp - 0.08 * sp;
        canvas.drawLine(Offset(tx, top), Offset(tx, bottom), thin);
      } else if (!isLast || layout.staffCount == 2) {
        canvas.drawLine(Offset(right, top), Offset(right, bottom), thin);
      }
    }
  }

  void _brace(Canvas c, double x, double top, double bottom, Color color) {
    // Brace glyph E000 is drawn one staff high at size 4sp; scale to span.
    final h = bottom - top;
    c.save();
    c.translate(x, bottom);
    c.scale(1, h / (4 * sp));
    glyph(c, 0xE000, 0, 0, color);
    c.restore();
  }

  void _header(Canvas c, int s, _System sys, double left, Color ink) {
    for (var st = 0; st < layout.staffCount; st++) {
      final clef = layout.clefOf(st);
      var x = left + 0.6 * sp;
      if (clef == Clef.treble) {
        glyph(c, 0xE050, x, layout.y(s, st, 2), ink);
      } else {
        glyph(c, 0xE062, x, layout.y(s, st, 6), ink);
      }
      x += 3.5 * sp;
      final k = layout.keyCount;
      for (final p in keySignaturePositions(k, clef)) {
        glyph(c, k > 0 ? 0xE262 : 0xE260, x, layout.y(s, st, p), ink);
        x += (k > 0 ? 1.0 : 0.95) * sp;
      }
      if (k != 0) x += 0.6 * sp;
      final time = layout.staff.time;
      if (sys.showTime && time != null) {
        final parts = time.split('/');
        final tw = layout._timeWidth() * sp;
        for (var r = 0; r < 2; r++) {
          final digits = parts[r];
          var dx = x + (tw - digits.length * 1.8 * sp) / 2;
          for (final ch in digits.codeUnits) {
            glyph(c, 0xE080 + ch - 48, dx, layout.y(s, st, r == 0 ? 6 : 2), ink);
            dx += 1.8 * sp;
          }
        }
      }
    }
  }

  void _event(Canvas c, int s, _Event ev, Color color) {
    final e = ev.event;
    final x = ev.x * sp;
    final ledger = Paint()
      ..color = color
      ..strokeWidth = 0.16 * sp;
    if (e.isRest) {
      final (code, pos) = switch (e.base) {
        'w' => (0xE4E3, 6),
        'h' => (0xE4E4, 4),
        'q' => (0xE4E5, 4),
        '8' => (0xE4E6, 4),
        _ => (0xE4E7, 4),
      };
      glyph(c, code, x, layout.y(s, 0, pos), color);
      if (e.dotted) {
        glyph(c, 0xE1E7, x + (ev.head + 0.4) * sp, layout.y(s, 0, 5), color);
      }
      return;
    }
    final head = switch (e.base) { 'w' => 0xE0A2, 'h' => 0xE0A3, _ => 0xE0A4 };
    final hw = ev.head * sp;
    for (final g in ev.groups) {
      final st = g.staffIndex;
      // Ledger lines.
      final top = g.positions.last, bottom = g.positions.first;
      final hasLeft = g.side.contains(-1), hasRight = g.side.contains(1);
      final lx0 = x - (hasLeft ? hw : 0) - 0.4 * sp;
      final lx1 = x + hw + (hasRight ? hw : 0) + 0.4 * sp;
      for (var p = 10; p <= top; p += 2) {
        c.drawLine(Offset(lx0, layout.y(s, st, p)), Offset(lx1, layout.y(s, st, p)), ledger);
      }
      for (var p = -2; p >= bottom; p -= 2) {
        c.drawLine(Offset(lx0, layout.y(s, st, p)), Offset(lx1, layout.y(s, st, p)), ledger);
      }
      for (var i = 0; i < g.positions.length; i++) {
        final p = g.positions[i];
        final hx = x + g.side[i] * hw;
        final yy = layout.y(s, st, p);
        glyph(c, head, hx, yy, color);
        final a = g.accs[i];
        if (a != null) {
          final code = switch (a) { -2 => 0xE264, -1 => 0xE260, 0 => 0xE261, 1 => 0xE262, _ => 0xE263 };
          glyph(c, code, x + layout._accidentalX(g, i) * sp, yy, color);
        }
        if (e.dotted) {
          final dotPos = p.isEven ? p + 1 : p;
          final dx = x + hw + (hasRight ? hw : 0) + (g.up && (e.base == '8' || e.base == '16') && ev.beamGroup == null ? 1.0 : 0.0) * sp + 0.35 * sp;
          glyph(c, 0xE1E7, dx, layout.y(s, st, dotPos), color);
        }
        if (letterNames) {
          final ly = layout.y(s, layout.staffCount - 1, 0) + (layout.below - 1.4) * sp;
          _letter(c, g.pitches[i], x + hw / 2, ly, color, ev);
        }
      }
      if (e.base == 'w') continue;
      if (ev.beamGroup != null) {
        continue; // stems drawn with the beam
      }
      final stem = _stemGeometry(s, ev, g);
      c.drawLine(Offset(stem.x, stem.from), Offset(stem.x, stem.to),
          Paint()..color = color..strokeWidth = 0.12 * sp);
      if (e.base == '8' || e.base == '16') {
        final code = switch ((e.base, g.up)) {
          ('8', true) => 0xE240,
          ('8', false) => 0xE241,
          (_, true) => 0xE242,
          (_, false) => 0xE243,
        };
        glyph(c, code, stem.x - 0.06 * sp, stem.to, color);
      }
    }
  }

  ({double x, double from, double to}) _stemGeometry(int s, _Event ev, _Group g, {double? tip}) {
    final hw = ev.head * sp;
    final x = ev.x * sp;
    final st = g.staffIndex;
    if (g.up) {
      final sx = x + hw - 0.06 * sp;
      final from = layout.y(s, st, g.positions.first) - 0.17 * sp;
      final topPos = g.positions.last;
      var to = layout.y(s, st, topPos) - _stemLen * sp;
      final mid = layout.y(s, st, 4);
      if (to > mid) to = mid;
      if (ev.event.base == '16') to -= 0.5 * sp;
      return (x: sx, from: from, to: tip ?? to);
    } else {
      final sx = x + 0.06 * sp;
      final from = layout.y(s, st, g.positions.last) + 0.17 * sp;
      var to = layout.y(s, st, g.positions.first) + _stemLen * sp;
      final mid = layout.y(s, st, 4);
      if (to < mid) to = mid;
      if (ev.event.base == '16') to += 0.5 * sp;
      return (x: sx, from: from, to: tip ?? to);
    }
  }

  void _beam(Canvas c, int s, List<int> b) {
    final evs = [for (final i in b) layout.events[i]];
    final gs = [for (final e in evs) e.groups.first];
    final up = gs.first.up;
    final dir = up ? -1.0 : 1.0;
    final stems = [for (var k = 0; k < evs.length; k++) _stemGeometry(s, evs[k], gs[k])];
    final x0 = stems.first.x, x1 = stems.last.x;
    var y0 = stems.first.to, y1 = stems.last.to;
    // Limit the slant to one space.
    final rise = (y1 - y0).clamp(-1.0 * sp, 1.0 * sp);
    final mean = (y0 + y1) / 2;
    y0 = mean - rise / 2;
    y1 = mean + rise / 2;
    double at(double x) => x1 == x0 ? y0 : y0 + (y1 - y0) * (x - x0) / (x1 - x0);
    // Every stem at least 2.5 spaces (3 with a second beam) from its note.
    var shift = 0.0;
    final has16 = evs.any((e) => e.event.base == '16');
    for (var k = 0; k < evs.length; k++) {
      final g = gs[k];
      final noteY = layout.y(s, g.staffIndex, up ? g.positions.last : g.positions.first);
      final need = (has16 ? 3.0 : 2.75) * sp;
      final d = (noteY - (at(stems[k].x) + shift)) * -dir;
      if (d < need) shift += (need - d) * dir;
    }
    y0 += shift;
    y1 += shift;
    final colorFor = [
      for (final e in evs) eventColors[e.index] ?? (e.index == cursor ? palette.sky : palette.ink)
    ];
    for (var k = 0; k < evs.length; k++) {
      c.drawLine(Offset(stems[k].x, stems[k].from), Offset(stems[k].x, at(stems[k].x)),
          Paint()..color = colorFor[k]..strokeWidth = 0.12 * sp);
    }
    final th = 0.5 * sp;
    final ink = Paint()..color = colorFor.every((x) => x == colorFor.first) ? colorFor.first : palette.ink;
    void bar(double xa, double xb, double offset) {
      final ya = at(xa) - dir * offset, yb = at(xb) - dir * offset;
      final path = Path()
        ..moveTo(xa, ya)
        ..lineTo(xb, yb)
        ..lineTo(xb, yb - dir * th)
        ..lineTo(xa, ya - dir * th)
        ..close();
      c.drawPath(path, ink);
    }

    final sx0 = x0 - 0.06 * sp, sx1 = x1 + 0.06 * sp;
    bar(sx0, sx1, 0);
    // Secondary beams for sixteenths.
    final off = th + 0.25 * sp;
    for (var k = 0; k < evs.length; k++) {
      if (evs[k].event.base != '16') continue;
      final nextIs16 = k + 1 < evs.length && evs[k + 1].event.base == '16';
      final prevIs16 = k > 0 && evs[k - 1].event.base == '16';
      if (nextIs16) {
        bar(stems[k].x - 0.06 * sp, stems[k + 1].x + 0.06 * sp, off);
      } else if (!prevIs16) {
        final toRight = k == 0;
        final xa = stems[k].x;
        final xb = toRight ? xa + 1.1 * sp : xa - 1.1 * sp;
        bar(math.min(xa, xb), math.max(xa, xb), off);
      }
    }
  }

  /// Ties, articulations, triplet brackets and dynamics.
  void _extras(Canvas c, int s, _System sys, Size size, Color ink) {
    final evs = layout.events;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.14 * sp;
    for (var i = sys.first; i <= sys.last; i++) {
      final ev = evs[i];
      final e = ev.event;
      if (e.isRest) continue;
      final color = eventColors[i] ?? (i == cursor ? palette.sky : ink);
      for (final g in ev.groups) {
        final hx = (ev.x + ev.head / 2) * sp;
        // Ties: curve on the side away from the stem, to the next event.
        if (e.tie) {
          final x0 = (ev.x + ev.head + 0.15) * sp;
          final x1 = i + 1 <= sys.last && i + 1 < evs.length
              ? (evs[i + 1].x - 0.15) * sp
              : size.width - 0.6 * sp;
          for (final pos in g.positions) {
            final dir = g.up ? 1.0 : -1.0; // +1 = below
            final y0 = layout.y(s, g.staffIndex, pos) + dir * 0.5 * sp;
            final path = Path()
              ..moveTo(x0, y0)
              ..quadraticBezierTo((x0 + x1) / 2, y0 + dir * 1.2 * sp, x1, y0);
            c.drawPath(path, stroke..color = color);
          }
        }
        if (e.staccato || e.accent) {
          final below = g.up;
          var pos = below ? g.positions.first - 2 : g.positions.last + 2;
          if (pos >= 0 && pos <= 8 && pos.isEven) pos += below ? -1 : 1;
          final y = layout.y(s, g.staffIndex, pos) + (below ? 0.3 : 0.3) * sp;
          if (e.staccato) {
            glyph(c, below ? 0xE4A3 : 0xE4A2, hx - 0.14 * sp, y, color);
            pos += below ? -2 : 2;
          }
          if (e.accent) {
            final ya = layout.y(s, g.staffIndex, pos) + 0.3 * sp;
            glyph(c, below ? 0xE4A1 : 0xE4A0, hx - 0.6 * sp, ya, color);
          }
        }
      }
    }
    for (final t in layout.triplets) {
      if (t.first < sys.first || t.last > sys.last) continue;
      final x0 = evs[t.first].x * sp;
      final x1 = (evs[t.last].x + evs[t.last].head) * sp;
      var top = 8;
      for (final i in t) {
        for (final g in evs[i].groups) {
          if (g.staffIndex == 0 && g.positions.isNotEmpty) {
            top = math.max(top, g.positions.last + (g.up ? 7 : 0));
          }
        }
      }
      final y = layout.y(s, 0, top + 2.5);
      final mid = (x0 + x1) / 2;
      final bracket = Paint()
        ..color = ink
        ..strokeWidth = 0.12 * sp;
      c.drawLine(Offset(x0, y + 0.6 * sp), Offset(x0, y), bracket);
      c.drawLine(Offset(x0, y), Offset(mid - 0.8 * sp, y), bracket);
      c.drawLine(Offset(mid + 0.8 * sp, y), Offset(x1, y), bracket);
      c.drawLine(Offset(x1, y), Offset(x1, y + 0.6 * sp), bracket);
      glyph(c, 0xE883, mid - 0.45 * sp, y + 0.7 * sp, ink, scale: 0.8);
    }
    for (final i in layout.dynamics) {
      if (i < sys.first || i > sys.last) continue;
      final ev = evs[i];
      final y = layout.y(s, layout.staffCount - 1, 0) + (layout.below - 0.6 - (letterNames ? 1.6 : 0)) * sp;
      glyph(c, dynamicGlyph(ev.event.dynamic!), (ev.x - 0.3) * sp, y, ink);
    }
  }

  void _letter(Canvas c, Pitch p, double cx, double y, Color color, _Event ev) {
    // One line per event, lowest note first; drawn once, for the lowest note.
    final all = [for (final g in ev.groups) ...g.pitches]..sort((a, b) => a.step.compareTo(b.step));
    if (all.first != p) return;
    final tp = TextPainter(
      text: TextSpan(
        text: all.map((q) => q.display).join(' '),
        style: textStyle.copyWith(
          fontSize: 1.25 * sp,
          height: 1,
          fontWeight: FontWeight.w700,
          color: color == palette.ink ? palette.inkSoft : color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, y));
  }

  @override
  bool shouldRepaint(_StaffPainter old) =>
      old.layout.staff != layout.staff ||
      old.layout.sp != layout.sp ||
      old.cursor != cursor ||
      old.eventColors != eventColors ||
      old.letterNames != letterNames ||
      old.palette != palette;
}
