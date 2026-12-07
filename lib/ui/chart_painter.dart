import 'package:flutter/material.dart';

import '../engine/horoscope.dart';
import '../i18n/lang.dart';

/// Kendaraya: square with both diagonals and an inner diamond, house 1
/// (lagnaya) in the top diamond.
///
/// TODO(confirm): direction of houses in the Sinhala kendaraya. Default is
/// anti-clockwise (house 2 in the top-left triangle). Set [clockwise] if a
/// real Lankan horoscope shows the other way.
class KendarayaChart extends StatelessWidget {
  const KendarayaChart({super.key, required this.horoscope, this.clockwise = false});

  final Horoscope horoscope;
  final bool clockwise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _ChartPainter(horoscope, clockwise, scheme),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.h, this.clockwise, this.scheme);

  final Horoscope h;
  final bool clockwise;
  final ColorScheme scheme;

  /// Label anchor for each house (fractions of the side), anti-clockwise.
  static const List<Offset> _anchors = [
    Offset(0.5, 0.25), // 1 top diamond
    Offset(0.25, 0.09), // 2 top-left triangle
    Offset(0.09, 0.25), // 3
    Offset(0.25, 0.5), // 4 left diamond
    Offset(0.09, 0.75), // 5
    Offset(0.25, 0.91), // 6
    Offset(0.5, 0.75), // 7 bottom diamond
    Offset(0.75, 0.91), // 8
    Offset(0.91, 0.75), // 9
    Offset(0.75, 0.5), // 10 right diamond
    Offset(0.91, 0.25), // 11
    Offset(0.75, 0.09), // 12
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final line = Paint()
      ..color = scheme.primary.withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final bg = Paint()..color = Color.alphaBlend(
        const Color(0xFFD4A537).withValues(alpha: 0.06), scheme.surface);

    canvas.drawRect(Offset.zero & size, bg);
    // Lagna house (top diamond) highlighted in gold.
    final lagnaHouse = Path()
      ..moveTo(s / 2, 0)
      ..lineTo(s * 0.75, s * 0.25)
      ..lineTo(s / 2, s / 2)
      ..lineTo(s * 0.25, s * 0.25)
      ..close();
    canvas.drawPath(lagnaHouse, Paint()..color = const Color(0xFFD4A537).withValues(alpha: 0.18));
    canvas.drawRect(Offset.zero & size, line..strokeWidth = 2.2);
    line.strokeWidth = 1.6;
    canvas.drawLine(Offset.zero, Offset(s, s), line);
    canvas.drawLine(Offset(s, 0), Offset(0, s), line);
    final diamond = Path()
      ..moveTo(s / 2, 0)
      ..lineTo(s, s / 2)
      ..lineTo(s / 2, s)
      ..lineTo(0, s / 2)
      ..close();
    canvas.drawPath(diamond, line);

    final first = h.firstHouseRashi;
    for (var house = 1; house <= 12; house++) {
      var a = _anchors[house - 1];
      if (clockwise) a = Offset(1 - a.dx, a.dy);
      final rashi = (first + house - 1) % 12;
      final small = house != 1 && house != 4 && house != 7 && house != 10;
      final grahas = h.inRashi(rashi);

      final lines = <InlineSpan>[
        TextSpan(
          text: '${rashi + 1}',
          style: TextStyle(
            fontFamily: 'NotoSansSinhala',
            fontSize: s * (small ? 0.032 : 0.038),
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (house == 1 && h.lagnaRashi != null)
          TextSpan(
            text: '\n${tr('ලග්නය', 'Lagna', 'லக்னம்')}',
            style: TextStyle(fontFamily: 'NotoSansSinhala', fontSize: s * 0.03, color: scheme.primary),
          ),
        for (final g in grahas)
          TextSpan(
            text: '\n${g.graha.shortLoc}${g.vakri ? tr('(ව)', '(R)', '(வ)') : ''}',
            style: TextStyle(
              fontFamily: 'NotoSansSinhala',
              fontSize: s * (small ? 0.036 : 0.042),
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
      ];
      final tp = TextPainter(
        text: TextSpan(children: lines),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: s * (small ? 0.2 : 0.3));

      // Triangles near the edge: keep text inside the triangle.
      var dy = a.dy * s - tp.height / 2;
      if (small && (house == 2 || house == 12)) dy = a.dy * s - tp.height * 0.3;
      if (small && (house == 6 || house == 8)) dy = a.dy * s - tp.height * 0.7;
      dy = dy.clamp(2, s - tp.height - 2);
      tp.paint(canvas, Offset(a.dx * s - tp.width / 2, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) =>
      old.h != h || old.clockwise != clockwise;
}

/// Rashi number legend under the chart.
String rashiLegend() => [
      for (var i = 0; i < 12; i++) '${i + 1} ${rashiL[i]}',
    ].join('  ·  ');
