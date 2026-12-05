/// Deeper marriage indicators and classical yogas found in a chart.
/// Pure Dart, no text: the Sinhala lives in yogas_si.dart.
library;

import '../engine/constants.dart';
import 'analysis.dart';

/// Natural malefics. Chandra and Budha are treated as benefic here.
const Set<Graha> papaGrahas = {
  Graha.ravi,
  Graha.kuja,
  Graha.shani,
  Graha.rahu,
  Graha.ketu,
};

const Set<int> kendra = {1, 4, 7, 10};
const Set<int> trikona = {5, 9};

/// Navamsha (D9) rashi of a sidereal longitude.
int navamshaOf(double longitude) => (norm360(longitude) * 9 / 30).floor() % 12;

/// Dignity of [g] if it stood in [rashi] (used for the navamsha).
Dignity dignityIn(Graha g, int rashi) {
  final u = uchchaRashi[g];
  if (u == rashi) return Dignity.uchcha;
  if (u != null && (u + 6) % 12 == rashi) return Dignity.neecha;
  if (swaRashi[g]?.contains(rashi) ?? false) return Dignity.swa;
  final rel = grahaFriendship[g]?[rashiLord[rashi]];
  return switch (rel) {
    1 => Dignity.mitra,
    -1 => Dignity.shatru,
    _ => Dignity.sama,
  };
}

// ---------------------------------------------------------------------------
// Marriage.
// ---------------------------------------------------------------------------

/// A traditional marriage indicator. [mismatch] is how much it points to an
/// unconventional / mismatched marriage; [delay] to a late marriage. Negative
/// values protect.
enum MarriageSign {
  rahuKetuIn7(2, 0.5),
  rahuKetuWithKaraka(1, 0.5),
  shaniIn7(1.5, 1.5),
  shaniOn7(1, 1),
  lord7Dusthana(1.5, 1),
  shukraAfflicted(1, 0.5),
  papaKartari7(1, 0.5),
  manyPapaIn7(1, 0.5),
  papaIn2(0.5, 0),
  raviIn7(0.5, 0.5),
  kujaShukra(0.5, -0.5),
  loveLink(0.5, -0.5),
  guruProtects(-1.5, -0.5),
  lord7Strong(-1, -1),

  /// Woman's chart: Guru (pati karaka) neecha or with Rahu, Ketu or Shani.
  guruAfflicted(1, 0.5);

  const MarriageSign(this.mismatch, this.delay);
  final double mismatch;
  final double delay;

  PalapalaTone get tone => mismatch < 0
      ? PalapalaTone.good
      : mismatch >= 1
      ? PalapalaTone.hard
      : PalapalaTone.mixed;
}

enum MarriageTiming { early, normal, late }

enum MismatchLevel { low, some, high }

class MarriageAnalysis {
  MarriageAnalysis(this.an) {
    lord7 = an.of(an.lordOfHouse(7));
    shukra = an.of(Graha.shukra);
    in7 = an.inHouse(7);
    papaIn7 = [
      for (final g in in7)
        if (papaGrahas.contains(g)) g,
    ];
    papaIn2 = [
      for (final g in an.inHouse(2))
        if (papaGrahas.contains(g)) g,
    ];
    shukraWith = [
      for (final g in shukra.conjunct)
        if (g == Graha.rahu || g == Graha.ketu || g == Graha.shani) g,
    ];
    final guru = an.of(Graha.guru);
    final shani = an.of(Graha.shani);
    final guruHurt =
        guru.dignity == Dignity.neecha ||
        guru.conjunct.any({Graha.rahu, Graha.ketu, Graha.shani}.contains);
    bool nodeWith(GrahaState s) =>
        s.conjunct.contains(Graha.rahu) || s.conjunct.contains(Graha.ketu);
    final kartari = [
      for (final g in [...an.inHouse(6), ...an.inHouse(8)])
        if (papaGrahas.contains(g)) g,
    ];
    kartariGrahas = kartari;

    signs = {
      if (in7.contains(Graha.rahu) || in7.contains(Graha.ketu))
        MarriageSign.rahuKetuIn7,
      if (nodeWith(lord7) || nodeWith(shukra)) MarriageSign.rahuKetuWithKaraka,
      // Shani in its own 7th house is Shasha, not a delay.
      if (in7.contains(Graha.shani) && lord7.graha != Graha.shani)
        MarriageSign.shaniIn7,
      if (!in7.contains(Graha.shani) &&
          lord7.graha != Graha.shani &&
          (shani.aspects.contains(7) ||
              lord7.conjunct.contains(Graha.shani) ||
              shukra.conjunct.contains(Graha.shani)))
        MarriageSign.shaniOn7,
      if (dusthana.contains(lord7.bhava)) MarriageSign.lord7Dusthana,
      if (shukra.dignity == Dignity.neecha ||
          shukra.asta ||
          shukraWith.isNotEmpty ||
          shukra.bhava == 6 ||
          shukra.bhava == 8)
        MarriageSign.shukraAfflicted,
      if (an.inHouse(6).any(papaGrahas.contains) &&
          an.inHouse(8).any(papaGrahas.contains))
        MarriageSign.papaKartari7,
      if (papaIn7.length >= 2) MarriageSign.manyPapaIn7,
      if (papaIn2.isNotEmpty) MarriageSign.papaIn2,
      if (in7.contains(Graha.ravi)) MarriageSign.raviIn7,
      if (shukra.conjunct.contains(Graha.kuja)) MarriageSign.kujaShukra,
      if (an.lordsConnected(5, 7)) MarriageSign.loveLink,
      // An afflicted Guru (neecha, or with Rahu, Ketu or Shani) does not protect.
      if (!guruHurt &&
          (in7.contains(Graha.guru) ||
              guru.aspects.contains(7) ||
              guru.aspects.contains(lord7.bhava) ||
              guru.aspects.contains(shukra.bhava) ||
              lord7.conjunct.contains(Graha.guru) ||
              shukra.conjunct.contains(Graha.guru)))
        MarriageSign.guruProtects,
      if (lord7.dignity == Dignity.uchcha ||
          lord7.dignity == Dignity.swa ||
          (lord7.strength == Strength.strong &&
              kendraTrikona.contains(lord7.bhava)))
        MarriageSign.lord7Strong,
    };

    female = an.h.input.female;
    if (female == true && guruHurt) {
      signs.add(MarriageSign.guruAfflicted);
    }

    // 8th house: mangalya sthana in a woman's chart, durability of the
    // marriage in any chart.
    in8 = an.inHouse(8);
    lord8 = an.of(an.lordOfHouse(8));
    guruOn8 = !in8.contains(Graha.guru) && guru.aspects.contains(8);
    var m8 = 0.0;
    for (final g in in8) {
      // A malefic in its own or uchcha rashi does half the harm.
      final d = an.of(g).dignity;
      final half = d == Dignity.swa || d == Dignity.uchcha;
      final v = switch (g) {
        Graha.guru => 1.5,
        Graha.kuja => -1.5,
        _ when papaGrahas.contains(g) => -1.0,
        _ => 0.5,
      };
      m8 += v < 0 && half ? v / 2 : v;
    }
    if (guruOn8) m8 += 1;
    if (lord8.strength == Strength.strong) m8 += 1;
    if (lord8.strength == Strength.weak) m8 -= 1;
    mangalyaScore = m8;

    mismatchScore = signs.fold(0.0, (s, x) => s + x.mismatch);
    var delay = signs.fold(0.0, (s, x) => s + x.delay);
    if (lord7.strength == Strength.weak) delay += 1;
    if (shukra.strength == Strength.weak) delay += 0.5;
    if (in7.any(isBenefic) && papaIn7.isEmpty) delay -= 1;
    if (shukra.strength == Strength.strong) delay -= 0.5;
    delayScore = delay;
  }

  final ChartAnalysis an;
  late final GrahaState lord7;
  late final GrahaState shukra;
  late final List<Graha> in7;
  late final List<Graha> papaIn7;
  late final List<Graha> papaIn2;
  late final List<Graha> kartariGrahas;

  /// Rahu, Ketu or Shani in the same rashi as Shukra.
  late final List<Graha> shukraWith;
  late final Set<MarriageSign> signs;
  late final double mismatchScore;
  late final double delayScore;

  /// From BirthInput.female.
  late final bool? female;
  late final List<Graha> in8;
  late final GrahaState lord8;

  /// Guru aspects the 8th house (without being in it).
  late final bool guruOn8;
  late final double mangalyaScore;

  PalapalaTone get mangalyaTone => mangalyaScore >= 1
      ? PalapalaTone.good
      : mangalyaScore <= -1.5
      ? PalapalaTone.hard
      : PalapalaTone.mixed;

  MismatchLevel get mismatch => mismatchScore >= 3
      ? MismatchLevel.high
      : mismatchScore >= 1.5
      ? MismatchLevel.some
      : MismatchLevel.low;

  MarriageTiming get timing => delayScore >= 2
      ? MarriageTiming.late
      : delayScore <= -1
      ? MarriageTiming.early
      : MarriageTiming.normal;

  int get rashi7 => an.rashiOfHouse(7);
}

// ---------------------------------------------------------------------------
// Classical yogas.
// ---------------------------------------------------------------------------

enum Yoga {
  gajaKesari(null, true),
  budhaAditya(LifeArea.education, true),
  chandraMangala(LifeArea.finance, true),
  ruchaka(null, true),
  bhadra(null, true),
  hamsa(null, true),
  malavya(LifeArea.marriage, true),
  shasha(null, true),
  rajaYoga(LifeArea.career, true),
  vipareeta(null, true),
  neechaBhanga(null, true),
  kemadruma(null, false),
  sakata(LifeArea.finance, false),
  kalaSarpa(null, false);

  const Yoga(this.area, this.good);

  /// Life area section it is shown in; null = general yoga section.
  final LifeArea? area;
  final bool good;
}

class FoundYoga {
  const FoundYoga(
    this.yoga, {
    this.grahas = const [],
    this.houses = const [],
    this.weak = false,
  });
  final Yoga yoga;

  /// Grahas that form it (for the text).
  final List<Graha> grahas;

  /// Houses involved (meaning depends on the yoga).
  final List<int> houses;

  /// Formed, but by a weak graha.
  final bool weak;
}

/// A kendra lord and a trikona lord that are connected.
typedef RajaPair = ({Graha kendraLord, int k, Graha trikonaLord, int t});

List<RajaPair> rajaPairs(ChartAnalysis an) {
  final out = <RajaPair>[];
  final seen = <String>{};
  for (final k in kendra) {
    for (final t in trikona) {
      final kl = an.lordOfHouse(k), tl = an.lordOfHouse(t);
      if (kl == tl) continue;
      final key = ([kl.index, tl.index]..sort()).join('-');
      if (seen.contains(key)) continue;
      if (an.lordsConnected(k, t)) {
        seen.add(key);
        out.add((kendraLord: kl, k: k, trikonaLord: tl, t: t));
      }
    }
  }
  return out;
}

/// Graha ruling both a kendra (4, 7, 10) and a trikona (5, 9).
Graha? yogaKaraka(ChartAnalysis an) {
  for (final s in an.states.values) {
    if (s.lordOf.any({4, 7, 10}.contains) && s.lordOf.any(trikona.contains)) {
      return s.graha;
    }
  }
  return null;
}

List<FoundYoga> findYogas(ChartAnalysis an) {
  final h = an.h;
  final moon = an.of(Graha.chandra);
  int fromMoon(GrahaState s) =>
      houseFrom(s.position.rashi, moon.position.rashi);
  final out = <FoundYoga>[];

  final guru = an.of(Graha.guru);
  final gm = fromMoon(guru);
  if (kendra.contains(gm)) {
    out.add(
      FoundYoga(
        Yoga.gajaKesari,
        grahas: [Graha.guru],
        houses: [gm],
        weak: guru.dignity == Dignity.neecha || guru.asta,
      ),
    );
  }

  final ravi = an.of(Graha.ravi), budha = an.of(Graha.budha);
  if (ravi.position.rashi == budha.position.rashi) {
    out.add(
      FoundYoga(
        Yoga.budhaAditya,
        grahas: [Graha.ravi, Graha.budha],
        houses: [ravi.bhava],
        weak: budha.asta,
      ),
    );
  }

  final kuja = an.of(Graha.kuja);
  final km = fromMoon(kuja);
  if (km == 1 || km == 7) {
    out.add(
      FoundYoga(
        Yoga.chandraMangala,
        grahas: [Graha.chandra, Graha.kuja],
        houses: [km],
      ),
    );
  }

  const mahapurusha = {
    Graha.kuja: Yoga.ruchaka,
    Graha.budha: Yoga.bhadra,
    Graha.guru: Yoga.hamsa,
    Graha.shukra: Yoga.malavya,
    Graha.shani: Yoga.shasha,
  };
  for (final e in mahapurusha.entries) {
    final s = an.of(e.key);
    if ((s.dignity == Dignity.uchcha || s.dignity == Dignity.swa) &&
        kendra.contains(s.bhava)) {
      out.add(
        FoundYoga(e.value, grahas: [e.key], houses: [s.bhava], weak: s.asta),
      );
    }
  }

  final pairs = rajaPairs(an);
  final karaka = yogaKaraka(an);
  if (pairs.isNotEmpty || karaka != null) {
    out.add(FoundYoga(Yoga.rajaYoga, grahas: [?karaka]));
  }

  final vip = <Graha>[];
  final vipHouses = <int>[];
  for (final n in dusthana) {
    final l = an.of(an.lordOfHouse(n));
    if (l.bhava != n && dusthana.contains(l.bhava) && !vip.contains(l.graha)) {
      vip.add(l.graha);
      vipHouses.add(n);
    }
  }
  if (vip.isNotEmpty) {
    out.add(FoundYoga(Yoga.vipareeta, grahas: vip, houses: vipHouses));
  }

  final lagnaRashi = an.first;
  bool kendraFromLagnaOrMoon(GrahaState s) =>
      kendra.contains(houseFrom(s.position.rashi, lagnaRashi)) ||
      kendra.contains(houseFrom(s.position.rashi, moon.position.rashi));
  for (final s in an.states.values) {
    if (s.dignity != Dignity.neecha) continue;
    final neechaLord = an.of(rashiLord[s.position.rashi]);
    final uchchaLord = an.of(rashiLord[uchchaRashi[s.graha]!]);
    if (kendraFromLagnaOrMoon(neechaLord) ||
        kendraFromLagnaOrMoon(uchchaLord)) {
      out.add(FoundYoga(Yoga.neechaBhanga, grahas: [s.graha]));
    }
  }

  // Kemadruma: no graha (but Ravi, Rahu, Ketu) beside Chandra, and none in
  // a kendra from Chandra to cancel it.
  const ignore = {Graha.ravi, Graha.rahu, Graha.ketu, Graha.chandra};
  final others = [
    for (final s in an.states.values)
      if (!ignore.contains(s.graha)) s,
  ];
  final beside = others.any((s) => fromMoon(s) == 2 || fromMoon(s) == 12);
  final cancel = others.any((s) => kendra.contains(fromMoon(s)));
  if (!beside && !cancel) out.add(const FoundYoga(Yoga.kemadruma));

  // Sakata: Chandra 6, 8 or 12 from Guru; cancelled if Chandra is in a
  // kendra from lagna.
  final mg = houseFrom(moon.position.rashi, guru.position.rashi);
  if ({6, 8, 12}.contains(mg) && !kendra.contains(moon.bhava)) {
    out.add(FoundYoga(Yoga.sakata, houses: [mg]));
  }

  // Kala sarpa: all seven grahas on one side of the Rahu-Ketu axis.
  final rahu = h.of(Graha.rahu).longitude;
  final sides = {
    for (final p in h.grahas)
      if (p.graha != Graha.rahu && p.graha != Graha.ketu)
        norm360(p.longitude - rahu) < 180,
  };
  if (sides.length == 1) out.add(const FoundYoga(Yoga.kalaSarpa));

  return out;
}
