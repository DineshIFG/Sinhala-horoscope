import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:hadahana/report/pdf_report.dart';

Horoscope _chart() {
  final birth = DateTime.utc(1990, 5, 15, 5);
  final longs = {for (final g in Graha.values) g: (g.index * 41.0 + 5) % 360};
  return Horoscope(
    input: const BirthInput(name: 'Nimal Perera', year: 1990, month: 5, day: 15, hour: 10,
        minute: 30, lat: 6.93, lon: 79.85, placeName: 'Colombo'),
    birthUtc: birth,
    julianDay: 0,
    ayanamsa: 23.7,
    lagnaLongitude: 94.3,
    grahas: [
      for (final g in Graha.values)
        GrahaPosition(graha: g, longitude: longs[g]!, speed: 1,
            bhava: (rashiOf(longs[g]!) - 3 + 12) % 12 + 1),
    ],
    dasha: vimshottari(longs[Graha.chandra]!, birth),
  );
}

void main() {
  test('file name is ASCII and has the birth date', () {
    expect(reportFileName(_chart()), 'lagnachat-Nimal-Perera-1990-05-15.pdf');
  });

  testWidgets('every report block lays out inside the page width', (tester) async {
    final h = _chart();
    final now = DateTime.utc(2026, 12, 4);
    final blocks = reportBlocks(h, buildPalapala(h, now: now), now);
    expect(blocks.length, greaterThan(10));
    for (final b in blocks) {
      await tester.pumpWidget(MaterialApp(
        home: Material(child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 523, child: b)]))),
      ));
      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byWidget(b));
      expect(size.height, lessThan(760), reason: 'block must fit on one A4 page');
    }
  });
}
