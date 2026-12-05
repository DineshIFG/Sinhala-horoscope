import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/palapala/analysis.dart';
import 'package:hadahana/palapala/areas_si.dart';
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

  test('every life area has texts and one section with a rating', () {
    for (final a in LifeArea.values) {
      expect(areaText[a.name], isNotNull, reason: a.name);
    }
    for (final g in Graha.values) {
      expect(careerFields[g.name], isNotNull);
      expect(studyFields[g.name], isNotNull);
    }
    final sections = buildPalapala(_chart(3), now: DateTime.utc(2026, 12, 4));
    for (final g in PalapalaGroup.values) {
      expect(sections.where((s) => s.group == g), isNotEmpty, reason: g.name);
    }
    for (final a in LifeArea.values) {
      final s = sections.singleWhere((s) => s.group == PalapalaGroup.of(a));
      expect(s.stars, inInclusiveRange(1, 5));
      expect(s.items.any((i) => i.heading == labelFuture), isTrue);
    }
  });

  test('dignity, lordship and aspects', () {
    // Lagna Mesha (0): Kuja rules 1 and 8, Shani rules 10 and 11.
    final an = ChartAnalysis(_chart(0));
    expect(an.of(Graha.kuja).lordOf, [1, 8]);
    expect(an.of(Graha.shani).lordOf, [10, 11]);
    expect(an.of(Graha.rahu).lordOf, isEmpty);
    for (final s in an.states.values) {
      expect(s.aspects, contains((s.bhava + 5) % 12 + 1)); // 7th aspect
    }
    // Shani at 6*41 = 246° (Dhanu, Guru's rashi): Guru is neutral to Shani.
    expect(an.of(Graha.shani).dignity, Dignity.sama);
    // Ravi at 0° Mesha: uchcha.
    expect(an.of(Graha.ravi).dignity, Dignity.uchcha);
  });

  test('future periods lie in the window, link to the area, and are ordered', () {
    final h = _chart(5, shift: 30);
    final an = ChartAnalysis(h);
    final now = DateTime.utc(2026, 12, 4);
    final until = now.add(const Duration(days: 15 * 366));
    for (final a in LifeArea.values) {
      final ps = an.areaPeriods(a, now);
      expect(ps.length, lessThanOrEqualTo(6));
      for (var i = 0; i < ps.length; i++) {
        final p = ps[i];
        expect(p.antara.end.isAfter(now), isTrue);
        expect(p.antara.start.isBefore(until), isTrue);
        expect(p.links, isNotEmpty);
        if (i > 0) expect(!p.antara.start.isBefore(ps[i - 1].antara.start), isTrue);
      }
    }
  });
}
