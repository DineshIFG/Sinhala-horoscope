import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:hadahana/palapala/texts_si.dart';

/// Builds a synthetic chart: lagna in [lagnaRashi] (null = time unknown),
/// grahas spread around the zodiac so every bhava and strength case is hit.
Horoscope _chart(int? lagnaRashi, {double shift = 0}) {
  final birth = DateTime.utc(1990, 5, 15, 5);
  final longs = <Graha, double>{
    for (final g in Graha.values) g: (g.index * 41.0 + shift) % 360,
  };
  final lagnaLon = lagnaRashi == null ? null : lagnaRashi * 30.0 + 10;
  final first = lagnaRashi ?? rashiOf(longs[Graha.chandra]!);
  return Horoscope(
    input: const BirthInput(
      name: 'test',
      year: 1990,
      month: 5,
      day: 15,
      hour: 10,
      minute: 30,
      lat: 6.93,
      lon: 79.85,
      placeName: 'Colombo',
    ),
    birthUtc: birth,
    julianDay: 0,
    ayanamsa: 0,
    lagnaLongitude: lagnaLon,
    grahas: [
      for (final g in Graha.values)
        GrahaPosition(
          graha: g,
          longitude: longs[g]!,
          speed: g == Graha.shani ? -0.01 : 1,
          bhava: (rashiOf(longs[g]!) - first + 12) % 12 + 1,
        ),
    ],
    dasha: vimshottari(longs[Graha.chandra]!, birth),
  );
}

void main() {
  test('every text table is complete', () {
    expect(lagnaText.length, 12);
    expect(nakathText.length, 27);
    expect(bhavaTopic.length, 12);
    expect(bhavaOutcome.length, 12);
    for (final g in Graha.values) {
      expect(grahaNature[g.name], isNotNull, reason: g.name);
      expect(dashaText[g.name], isNotNull, reason: g.name);
      expect(antaraEffect[g.name], isNotNull, reason: g.name);
    }
  });

  test('palapala builds for every lagna, with and without birth time', () {
    final transits = {
      for (final g in Graha.values) g: (g.index * 67.0) % 360,
    };
    for (var shift = 0.0; shift < 360; shift += 30) {
      for (final lagna in [null, ...List.generate(12, (i) => i)]) {
        final h = _chart(lagna, shift: shift);
        final sections = buildPalapala(
          h,
          now: DateTime.utc(2026, 12, 4),
          transits: transits,
        );
        expect(sections.first.title.contains('ලග්න'), lagna != null);
        for (final s in sections) {
          expect(s.intro, isNotEmpty);
          expect(s.items, isNotEmpty);
          for (final i in s.items) {
            expect(i.text.trim(), isNotEmpty);
            expect(i.text, isNot(contains('{')), reason: i.text);
          }
        }
        final grahaSection = sections.last;
        expect(grahaSection.items.length, Graha.values.length);
      }
    }
  });
}
