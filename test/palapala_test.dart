import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/palapala/analysis.dart';
import 'package:hadahana/palapala/areas_si.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:hadahana/palapala/texts_si.dart';
import 'package:hadahana/palapala/yogas.dart';
import 'package:hadahana/palapala/yogas_si.dart';

/// Builds a synthetic chart: lagna in [lagnaRashi] (null = time unknown),
/// grahas spread around the zodiac so every bhava and strength case is hit.
Horoscope _chart(int? lagnaRashi, {double shift = 0, Map<Graha, double>? at, bool? female}) {
  final birth = DateTime.utc(1990, 5, 15, 5);
  final longs = <Graha, double>{
    for (final g in Graha.values) g: at?[g] ?? (g.index * 41.0 + shift) % 360,
  };
  final lagnaLon = lagnaRashi == null ? null : lagnaRashi * 30.0 + 10;
  final first = lagnaRashi ?? rashiOf(longs[Graha.chandra]!);
  return Horoscope(
    input: BirthInput(
      female: female,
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

  test('marriage and yoga texts are complete', () {
    for (final g in Graha.values) {
      expect(grahaIn7[g.name], isNotNull, reason: g.name);
      expect(spouseByLord[g.name], isNotNull, reason: g.name);
    }
    expect(lord7InHouse.length, 12);
    expect(spouseByRashi.length, 12);
    for (final s in MarriageSign.values) {
      expect(marriageSignText[s.name], isNotNull, reason: s.name);
      if (s.mismatch > 0) expect(mismatchReason[s.name], isNotNull, reason: s.name);
      if (s.mismatch < 0) expect(protectReason[s.name], isNotNull, reason: s.name);
    }
    for (final y in Yoga.values) {
      expect(yogaText[y.name], isNotNull, reason: y.name);
    }
  });

  test('navamsha', () {
    expect(navamshaOf(0), 0); // Mesha starts at Mesha
    expect(navamshaOf(30), 9); // Vrishabha starts at Makara
    expect(navamshaOf(60), 6); // Mithuna starts at Tula
    expect(navamshaOf(90), 3); // Kataka starts at Kataka
    expect(navamshaOf(359.9), 11);
  });

  test('Rahu and Shani in the 7th point to an unconventional, late marriage', () {
    // Mesha lagna: 7th is Tula (180°+). Rahu and Shani there, Shukra (7th
    // lord) neecha in the 6th, Guru in the 2nd (no aspect on 7).
    final h = _chart(0, at: {
      Graha.ravi: 20,
      Graha.chandra: 100,
      Graha.kuja: 130,
      Graha.budha: 25,
      Graha.guru: 45,
      Graha.shukra: 165,
      Graha.shani: 190,
      Graha.rahu: 200,
      Graha.ketu: 20,
    });
    final m = MarriageAnalysis(ChartAnalysis(h));
    expect(m.in7, containsAll([Graha.shani, Graha.rahu]));
    expect(m.signs, containsAll([
      MarriageSign.rahuKetuIn7,
      MarriageSign.shaniIn7,
      MarriageSign.lord7Dusthana,
      MarriageSign.manyPapaIn7,
    ]));
    expect(m.mismatch, MismatchLevel.high);
    expect(m.timing, MarriageTiming.late);

    final sections = buildPalapala(h, now: DateTime.utc(2026, 12, 4));
    final marriage = sections.singleWhere((s) => s.group == PalapalaGroup.marriage);
    final mm = marriage.items.singleWhere((i) => i.heading == labelMismatch);
    expect(mm.tone, PalapalaTone.hard);
    expect(marriage.items.any((i) => i.heading == labelIn7 && i.text.contains('රාහු')), isTrue);
    // Age 36 now: past marriage windows are listed for checking.
    expect(marriage.items.any((i) => i.heading == labelWindows), isTrue);
  });

  test('Guru in the 7th with a strong 7th lord is a well matched marriage', () {
    // Mesha lagna: Guru in Tula (7), Shukra in Tula (own rashi, 7th lord).
    final h = _chart(0, at: {
      Graha.ravi: 100,
      Graha.chandra: 40,
      Graha.kuja: 280,
      Graha.budha: 110,
      Graha.guru: 185,
      Graha.shukra: 195,
      Graha.shani: 300,
      Graha.rahu: 70,
      Graha.ketu: 250,
    });
    final m = MarriageAnalysis(ChartAnalysis(h));
    expect(m.signs, containsAll([MarriageSign.guruProtects, MarriageSign.lord7Strong]));
    expect(m.mismatch, MismatchLevel.low);
    expect(m.timing, isNot(MarriageTiming.late));
  });

  test('yogas', () {
    // Mesha lagna. Guru in Kataka (uchcha, 4th) = Hamsa, kendra from
    // Chandra in Mesha = Gaja Kesari. Ravi + Budha in Mesha = Budha-Aditya.
    final h = _chart(0, at: {
      Graha.ravi: 10,
      Graha.chandra: 5,
      Graha.kuja: 280,
      Graha.budha: 25,
      Graha.guru: 95,
      Graha.shukra: 40,
      Graha.shani: 300,
      Graha.rahu: 150,
      Graha.ketu: 330,
    });
    final ys = findYogas(ChartAnalysis(h)).map((y) => y.yoga).toSet();
    expect(ys, containsAll([Yoga.hamsa, Yoga.gajaKesari, Yoga.budhaAditya, Yoga.ruchaka]));
    expect(ys, isNot(contains(Yoga.kalaSarpa)));

    final sections = buildPalapala(h, now: DateTime.utc(2026, 12, 4));
    final edu = sections.singleWhere((s) => s.group == PalapalaGroup.education);
    expect(edu.items.any((i) => i.heading == yogaText['budhaAditya']!.title), isTrue);
    expect(sections.any((s) => s.title == yogaSectionTitle), isTrue);
  });

  test('kala sarpa when all grahas are on one side of Rahu', () {
    final h = _chart(0, at: {
      Graha.rahu: 0,
      Graha.ketu: 180,
      Graha.ravi: 10,
      Graha.chandra: 40,
      Graha.kuja: 70,
      Graha.budha: 20,
      Graha.guru: 100,
      Graha.shukra: 130,
      Graha.shani: 160,
    });
    expect(findYogas(ChartAnalysis(h)).map((y) => y.yoga), contains(Yoga.kalaSarpa));
  });

  group('gender', () {
    // Mesha lagna; 8th is Vrishchika (210°+). Kuja and Shani there, Guru
    // neecha in Makara with Rahu.
    const at = <Graha, double>{
      Graha.ravi: 20,
      Graha.chandra: 100,
      Graha.kuja: 215,
      Graha.budha: 25,
      Graha.guru: 275,
      Graha.shukra: 50,
      Graha.shani: 225,
      Graha.rahu: 280,
      Graha.ketu: 100,
    };
    PalapalaSection marriage(bool? female) =>
        buildPalapala(_chart(0, at: at, female: female), now: DateTime.utc(2026, 12, 4))
            .singleWhere((s) => s.group == PalapalaGroup.marriage);
    String all(PalapalaSection s) => s.items.map((i) => '${i.heading} ${i.text}').join('\n');

    test('woman: mangalya sthana, Guru as pati karaka, husband wording', () {
      final s = marriage(true);
      final m8 = s.items.singleWhere((i) => i.heading == label8Female);
      expect(m8.tone, PalapalaTone.hard);
      expect(m8.text, contains('කුජ 8 වන ගෙයි'));
      final guru = s.items.singleWhere((i) => i.heading == labelGuruPati);
      expect(guru.tone, PalapalaTone.hard);
      final m = MarriageAnalysis(ChartAnalysis(_chart(0, at: at, female: true)));
      expect(m.signs, contains(MarriageSign.guruAfflicted));
      final text = all(s);
      expect(text, isNot(contains('සහකාරිය')));
      expect(text, contains('සහකරු'));
    });

    test('man: 8th house as durability, no Guru item, wife wording', () {
      final s = marriage(false);
      expect(s.items.any((i) => i.heading == label8), isTrue);
      expect(s.items.any((i) => i.heading == labelGuruPati), isFalse);
      final m = MarriageAnalysis(ChartAnalysis(_chart(0, at: at, female: false)));
      expect(m.signs, isNot(contains(MarriageSign.guruAfflicted)));
      final text = all(s);
      expect(text, isNot(contains('සහකරු/')));
      expect(text, isNot(contains('සහකරු ')));
      expect(text, contains('සහකාරිය'));
    });

    test('unknown gender keeps neutral wording', () {
      expect(all(marriage(null)), contains('සහකරු/සහකාරිය'));
    });
  });
}
