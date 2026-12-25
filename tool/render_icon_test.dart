// Renders the app icon straight into android/ and web/.
// Run: flutter test tool/render_icon_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const moss = ui.Color(0xFF3E6B4E);
const mossDeep = ui.Color(0xFF345C43);
const paper = ui.Color(0xFFF5EFE3);
const paperShade = ui.Color(0xFFE4DCCB);
const walnut = ui.Color(0xFF2A2823);
const walnutTop = ui.Color(0xFF4A3F33);

/// Paints the keyboard motif centred in a [s]x[s] square, [w] = width fraction.
void keys(ui.Canvas c, double s, double w, {bool mono = false, ui.Color? whiteKey}) {
  final kw = s * w; // keyboard width
  final kh = kw * 0.72;
  final left = (s - kw) / 2, top = (s - kh) / 2;
  final r = kw * 0.07;
  final outer = ui.RRect.fromLTRBR(left, top, left + kw, top + kh, ui.Radius.circular(r));
  final p = ui.Paint()..isAntiAlias = true;
  if (mono) {
    // Monochrome: white keys as filled shape, gaps and black keys cut out.
    c.saveLayer(null, ui.Paint());
    c.drawRRect(outer, p..color = const ui.Color(0xFFFFFFFF));
    _cuts(c, left, top, kw, kh, ui.Paint()..blendMode = ui.BlendMode.clear, gapOnly: false);
    c.restore();
    return;
  }
  // Soft shadow under the card.
  c.drawRRect(outer.shift(ui.Offset(0, kw * 0.025)), p..color = const ui.Color(0x33000000));
  c.drawRRect(outer, p..color = whiteKey ?? paper);
  _cuts(c, left, top, kw, kh, p..color = walnut, gapOnly: false, gapColor: paperShade);
  // Walnut fallboard along the top edge, with a thin moss felt line.
  c.save();
  c.clipRRect(outer);
  final band = kh * 0.13;
  c.drawRect(ui.Rect.fromLTWH(left, top, kw, band), ui.Paint()..color = walnutTop);
  c.drawRect(ui.Rect.fromLTWH(left, top + band, kw, kh * 0.025), ui.Paint()..color = const ui.Color(0xFF7FA486));
  c.restore();
}

void _cuts(ui.Canvas c, double left, double top, double kw, double kh, ui.Paint p,
    {required bool gapOnly, ui.Color? gapColor}) {
  final whiteW = kw / 7;
  final gap = kw * 0.018;
  final gp = gapColor == null ? p : (ui.Paint()..color = gapColor..isAntiAlias = true);
  for (var i = 1; i < 7; i++) {
    final x = left + whiteW * i;
    c.drawRect(ui.Rect.fromLTRB(x - gap / 2, top, x + gap / 2, top + kh), gp);
  }
  // Black keys over C#, D#, F#, G#, A#: 2 + 3 grouping.
  final bw = whiteW * 0.62, bh = kh * 0.62;
  final br = ui.Radius.circular(bw * 0.18);
  for (final i in [1, 2, 4, 5, 6]) {
    final cx = left + whiteW * i;
    c.drawRRect(
        ui.RRect.fromRectAndCorners(ui.Rect.fromLTRB(cx - bw / 2, top - 1, cx + bw / 2, top + bh),
            bottomLeft: br, bottomRight: br),
        p);
  }
}

typedef Painter = void Function(ui.Canvas c, double s);

Future<void> out(String path, int size, Painter paint) async {
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  paint(c, size.toDouble());
  final img = await rec.endRecording().toImage(size, size);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void bg(ui.Canvas c, double s) {
  final rect = ui.Rect.fromLTWH(0, 0, s, s);
  c.drawRect(
      rect,
      ui.Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [moss, mossDeep]));
}

// Legacy icon: rounded moss square with keyboard.
void legacy(ui.Canvas c, double s) {
  final m = s * 0.04;
  c.save();
  c.clipRRect(ui.RRect.fromLTRBR(m, m, s - m, s - m, ui.Radius.circular(s * 0.22)));
  bg(c, s);
  c.restore();
  keys(c, s, 0.66);
}

void full(ui.Canvas c, double s) {
  bg(c, s);
  keys(c, s, 0.68);
}

void main() {
  test('icon', () async {
    const res = 'android/app/src/main/res';
    const dens = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
    for (final e in dens.entries) {
      final d = '$res/mipmap-${e.key}';
      await out('$d/ic_launcher.png', (48 * e.value).round(), legacy);
      final a = (108 * e.value).round();
      // Adaptive layers: motif fits inside the 66/108 safe circle.
      await out('$d/ic_launcher_foreground.png', a, (c, s) => keys(c, s, 0.50));
      await out('$d/ic_launcher_background.png', a, bg);
      await out('$d/ic_launcher_monochrome.png', a, (c, s) => keys(c, s, 0.50, mono: true));
    }
    await out('web/favicon.png', 32, full);
    await out('web/icons/Icon-192.png', 192, full);
    await out('web/icons/Icon-512.png', 512, full);
    // Maskable: motif inside the 80% safe circle.
    await out('web/icons/Icon-maskable-192.png', 192, (c, s) { bg(c, s); keys(c, s, 0.58); });
    await out('web/icons/Icon-maskable-512.png', 512, (c, s) { bg(c, s); keys(c, s, 0.58); });
  });
}
