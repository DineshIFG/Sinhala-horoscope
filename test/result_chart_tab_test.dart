import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/ui/result_screen.dart';
import 'package:hadahana/ui/theme.dart';

/// Chart with the lagna 0.4° into Kataka: lagna sandhi.
Horoscope _sandhiChart() {
  final birth = DateTime.utc(1990, 5, 15, 5);
  final longs = {for (final g in Graha.values) g: (g.index * 41.0 + 5) % 360};
  return Horoscope(
    input: const BirthInput(name: 'Nimal Perera', year: 1990, month: 5, day: 15, hour: 10,
        minute: 30, lat: 6.93, lon: 79.85, placeName: 'Colombo'),
    birthUtc: birth,
    julianDay: 0,
    ayanamsa: 23.7,
    lagnaLongitude: 90.4,
    grahas: [
      for (final g in Graha.values)
        GrahaPosition(graha: g, longitude: longs[g]!, speed: 1,
            bhava: (rashiOf(longs[g]!) - 3 + 12) % 12 + 1),
    ],
    dasha: vimshottari(longs[Graha.chandra]!, birth),
  );
}

void main() {
  testWidgets('chart tab shows birth details, sandhi warning and share button', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: ResultScreen(horoscope: _sandhiChart()),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lagna_sandhi')), findsOneWidget);
    expect(find.byKey(const Key('share_chart')), findsOneWidget);
    expect(find.textContaining('ඉෂ්ට කාලය', findRichText: true), findsOneWidget);
    expect(find.text('ශක වර්ෂ'), findsOneWidget);
    expect(find.textContaining('උපනිද්දී ඉතිරි දශාව', findRichText: true), findsOneWidget);
  });
}
