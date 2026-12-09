/// Simple line drawings of an open right palm (thumb on the right, as you
/// look at your own hand). Drawn in the theme's colours, so they work in
/// light and dark mode and need no image files.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../palm/palm_data.dart';

class PalmSketch extends StatelessWidget {
  const PalmSketch(this.draw, {super.key, this.size = 140});
  final PalmDraw draw;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      child: CustomPaint(
        size: Size(size * 100 / 140, size),
        painter: PalmPainter(draw, ink: s.onSurfaceVariant, accent: s.primary, fill: s.surfaceContainerHighest),
      ),
    );
  }
}

class PalmPainter extends CustomPainter {
  PalmPainter(this.d, {required this.ink, required this.accent, required this.fill});
  final PalmDraw d;
  final Color ink, accent, fill;

  // Drawing box is 100 x 140 units.
  static const _l = 18.0, _r = 74.0, _b = 132.0;
  double get _t => d.longPalm ? 60.0 : 70.0;
  double get _w => _r - _l;
  double get _h => _b - _t;

  bool _hi(PalmFocus f) => d.focus == PalmFocus.all || d.focus == f;

  Paint _stroke(bool hi, {double w = 1.6}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = hi ? w * 1.9 : w
    ..color = hi ? accent : ink.withValues(alpha: 0.38);

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width / 100, size.height / 140);
    canvas.save();
    canvas.translate((size.width - 100 * k) / 2, (size.height - 140 * k) / 2);
    canvas.scale(k);

    final body = Paint()..color = fill;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = ink.withValues(alpha: 0.6);
    final shapeHi = _hi(PalmFocus.shape);
    final outlineHi = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = accent;

    // Thumb.
    canvas.save();
    canvas.translate(_r - 3, _b - 34);
    final flexible = d.thumbFlexible ?? false;
    canvas.rotate((flexible ? 58 : 32) * math.pi / 180);
    final thumb = RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -36, 14, 40), const Radius.circular(7));
    canvas.drawRRect(thumb, body);
    canvas.drawRRect(thumb, _hi(PalmFocus.thumb) || shapeHi ? outlineHi : outline);
    canvas.restore();

    // Fingers: little, ring, middle, index (index is next to the thumb).
    final xs = [25.0, 38.5, 52.0, 65.5];
    final scale = d.longFingers ? 1.18 : 0.86;
    final ring = d.ringLonger == null ? 34.0 : (d.ringLonger! ? 37.0 : 31.0);
    final index = d.ringLonger == null ? 34.0 : (d.ringLonger! ? 31.0 : 37.0);
    final lens = [25.0, ring, 39.0, index].map((x) => x * scale).toList();
    for (var i = 0; i < 4; i++) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(xs[i] - 6, _t - lens[i], 12, lens[i] + 8), const Radius.circular(6));
      canvas.drawRRect(r, body);
      final hi = shapeHi || (d.focus == PalmFocus.fingers && (i == 1 || i == 3));
      canvas.drawRRect(r, hi ? outlineHi : outline);
    }

    // Palm and wrist.
    final palm = RRect.fromRectAndRadius(Rect.fromLTRB(_l, _t, _r, _b), const Radius.circular(14));
    canvas.drawRRect(palm, body);
    canvas.drawRRect(palm, shapeHi ? outlineHi : outline);
    canvas.drawLine(Offset(_l + 8, _b), Offset(_l + 8, 140), outline);
    canvas.drawLine(Offset(_r - 8, _b), Offset(_r - 8, 140), outline);

    // Mounts.
    final mounts = {
      'guru': Offset(xs[3], _t + 9),
      'shani': Offset(xs[2], _t + 9),
      'ravi': Offset(xs[1], _t + 9),
      'budha': Offset(xs[0], _t + 10),
      'shukra': Offset(_r - _w * 0.2, _b - _h * 0.24),
      'chandra': Offset(_l + _w * 0.17, _b - _h * 0.26),
    };
    for (final e in mounts.entries) {
      if (!d.allMounts && d.mount != e.key) continue;
      canvas.drawCircle(e.value, 7, Paint()..color = accent.withValues(alpha: 0.18));
      canvas.drawCircle(e.value, 7, _stroke(true, w: 0.9));
    }

    // Lines.
    _line(canvas, _life(d.life ?? 'wide'), _hi(PalmFocus.life), broken: d.life == 'broken');
    _line(canvas, _head(d.head ?? 'straight'), _hi(PalmFocus.head));
    _line(canvas, _heart(d.heart ?? 'between'), _hi(PalmFocus.heart));
    final fate = d.fate ?? (d.showFate ? 'clear' : 'none');
    if (fate != 'none') _line(canvas, _fate(fate), _hi(PalmFocus.fate), dashed: fate == 'faint');

    canvas.restore();
  }

  void _line(Canvas c, Path p, bool hi, {bool broken = false, bool dashed = false}) {
    final paint = _stroke(hi);
    if (!broken && !dashed) {
      c.drawPath(p, paint);
      return;
    }
    for (final m in p.computeMetrics()) {
      if (broken) {
        c.drawPath(m.extractPath(0, m.length * 0.48), paint);
        c.drawPath(m.extractPath(m.length * 0.56, m.length), paint);
        // A short sister line beside the gap.
        c.drawPath(m.extractPath(m.length * 0.40, m.length * 0.66).shift(const Offset(-4, 0)), paint);
      } else {
        for (var s = 0.0; s < m.length; s += 7) {
          c.drawPath(m.extractPath(s, math.min(s + 4, m.length)), paint);
        }
      }
    }
  }

  Offset _p(double fx, double fy) => Offset(_l + _w * fx, _t + _h * fy);

  Path _life(String v) {
    final s = _p(0.95, 0.22);
    final p = Path()..moveTo(s.dx, s.dy);
    switch (v) {
      case 'close':
        p.cubicTo(_p(0.62, 0.35).dx, _p(0.62, 0.35).dy, _p(0.66, 0.75).dx, _p(0.66, 0.75).dy,
            _p(0.78, 0.99).dx, _p(0.78, 0.99).dy);
      default:
        p.cubicTo(_p(0.32, 0.32).dx, _p(0.32, 0.32).dy, _p(0.38, 0.82).dx, _p(0.38, 0.82).dy, _p(0.66, 0.99).dx, _p(0.66, 0.99).dy);
    }
    return p;
  }

  Path _head(String v) {
    final s = _p(0.95, 0.25);
    final p = Path()..moveTo(s.dx, s.dy);
    switch (v) {
      case 'slope':
        p.cubicTo(_p(0.55, 0.30).dx, _p(0.55, 0.30).dy, _p(0.25, 0.45).dx, _p(0.25, 0.45).dy, _p(0.10, 0.70).dx, _p(0.10, 0.70).dy);
      case 'short':
        p.quadraticBezierTo(_p(0.70, 0.28).dx, _p(0.70, 0.28).dy, _p(0.45, 0.33).dx, _p(0.45, 0.33).dy);
      default:
        p.quadraticBezierTo(_p(0.50, 0.30).dx, _p(0.50, 0.30).dy, _p(0.04, 0.37).dx, _p(0.04, 0.37).dy);
    }
    return p;
  }

  Path _heart(String v) {
    final s = _p(0.02, 0.13);
    final p = Path()..moveTo(s.dx, s.dy);
    switch (v) {
      case 'index':
        p.cubicTo(_p(0.40, 0.20).dx, _p(0.40, 0.20).dy, _p(0.72, 0.20).dx, _p(0.72, 0.20).dy,
            _p(0.82, 0.01).dx, _p(0.82, 0.01).dy);
      case 'middle':
        p.quadraticBezierTo(_p(0.30, 0.18).dx, _p(0.30, 0.18).dy, _p(0.58, 0.11).dx, _p(0.58, 0.11).dy);
      case 'straight':
        p.quadraticBezierTo(_p(0.50, 0.18).dx, _p(0.50, 0.18).dy, _p(0.97, 0.16).dx, _p(0.97, 0.16).dy);
      default: // between
        p.cubicTo(_p(0.30, 0.19).dx, _p(0.30, 0.19).dy, _p(0.58, 0.17).dx, _p(0.58, 0.17).dy, _p(0.66, 0.02).dx, _p(0.66, 0.02).dy);
    }
    return p;
  }

  Path _fate(String v) {
    final top = _p(0.60, 0.03);
    final from = v == 'mid' ? _p(0.57, 0.55) : _p(0.55, 0.99);
    return Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(_p(0.62, 0.5).dx, _p(0.62, 0.5).dy, top.dx, top.dy);
  }

  @override
  bool shouldRepaint(PalmPainter old) => old.d != d || old.ink != ink || old.accent != accent || old.fill != fill;
}

/// For tests: lets a test paint the sketch into a picture without a widget.
ui.Picture paintPalmForTest(PalmDraw d) {
  final rec = ui.PictureRecorder();
  PalmPainter(d, ink: Colors.black, accent: Colors.indigo, fill: Colors.white).paint(Canvas(rec), const Size(100, 140));
  return rec.endRecording();
}
