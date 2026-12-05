/// Deeper chart analysis used by the palapala: graha dignity, combustion,
/// house lordship, aspects (drishti), and per life-area scoring with the
/// dasha periods that will activate each area. Pure Dart, no text.
library;

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/horoscope.dart';

enum PalapalaTone { good, mixed, hard }

/// Rashi dignity of a graha.
enum Dignity { uchcha, swa, mitra, sama, shatru, neecha }

enum Strength { strong, medium, weak }

const Set<Graha> beneficGrahas = {
  Graha.guru,
  Graha.shukra,
  Graha.budha,
  Graha.chandra,
};

bool isBenefic(Graha g) => beneficGrahas.contains(g);

const Set<int> kendraTrikona = {1, 4, 5, 7, 9, 10};
const Set<int> upachaya = {3, 6, 10, 11};
const Set<int> dusthana = {6, 8, 12};

/// Distance from Ravi (degrees) inside which a graha is asta (combust).
double? _astaOrb(GrahaPosition p) => switch (p.graha) {
      Graha.chandra => 12,
      Graha.kuja => 17,
      Graha.budha => p.vakri ? 12 : 14,
      Graha.guru => 11,
      Graha.shukra => p.vakri ? 8 : 10,
      Graha.shani => 15,
      _ => null,
    };

/// Houses aspected, counted from the graha's own house (7 = opposite).
List<int> drishtiOffsets(Graha g) => switch (g) {
      Graha.kuja => const [4, 7, 8],
      Graha.guru => const [5, 7, 9],
      Graha.shani => const [3, 7, 10],
      _ => const [7],
    };

int houseFrom(int rashi, int firstRashi) => (rashi - firstRashi + 12) % 12 + 1;

int _plus(int house, int offset) => (house - 1 + offset - 1) % 12 + 1;

class GrahaState {
  GrahaState({
    required this.position,
    required this.dignity,
    required this.asta,
    required this.lordOf,
    required this.aspects,
    required this.conjunct,
  });

  final GrahaPosition position;
  final Dignity dignity;

  /// Too close to Ravi: its results are weakened.
  final bool asta;

  /// Houses (1..12) whose rashi this graha rules.
  final List<int> lordOf;

  /// Houses (1..12) this graha aspects.
  final List<int> aspects;

  /// Other grahas in the same rashi.
  final List<Graha> conjunct;

  Graha get graha => position.graha;
  int get bhava => position.bhava;

  /// Roughly -5 (very weak) .. +5 (very strong).
  int get score {
    var s = switch (dignity) {
      Dignity.uchcha => 3,
      Dignity.swa => 2,
      Dignity.mitra => 1,
      Dignity.sama => 0,
      Dignity.shatru => -1,
      Dignity.neecha => -3,
    };
    final b = bhava;
    if (isBenefic(graha)) {
      if (kendraTrikona.contains(b) || b == 11 || b == 2) s += 1;
      if (dusthana.contains(b)) s -= 1;
    } else {
      if (upachaya.contains(b)) s += 1;
      if (b == 8 || b == 12) s -= 1;
    }
    if (asta) s -= 1;
    return s;
  }

  Strength get strength => score >= 2
      ? Strength.strong
      : score <= -1
          ? Strength.weak
          : Strength.medium;
}

Dignity dignityOf(GrahaPosition p) {
  if (p.uchcha) return Dignity.uchcha;
  if (p.neecha) return Dignity.neecha;
  if (p.swakshethra) return Dignity.swa;
  final lord = rashiLord[p.rashi];
  final rel = grahaFriendship[p.graha]?[lord];
  if (rel == null) return Dignity.sama; // Rahu, Ketu
  return switch (rel) {
    1 => Dignity.mitra,
    -1 => Dignity.shatru,
    _ => Dignity.sama,
  };
}

/// The areas of life the palapala covers separately.
enum LifeArea {
  education(5, [4, 9], [Graha.budha, Graha.guru]),
  marriage(7, [2], [Graha.shukra]),
  career(10, [6, 11], [Graha.ravi, Graha.shani]),
  finance(2, [11, 9], [Graha.guru]),
  health(1, [], [Graha.ravi, Graha.chandra]);

  const LifeArea(this.house, this.secondary, this.karakas);

  /// Main bhava of this area.
  final int house;

  /// Supporting bhava.
  final List<int> secondary;

  /// Natural significators.
  final List<Graha> karakas;
}

/// Why a graha is connected to a life area.
enum AreaLink { lordOfMain, lordOfSecondary, inMain, karaka, aspectsMain }

class AreaPeriod {
  AreaPeriod({
    required this.maha,
    required this.antara,
    required this.links,
    required this.relevance,
    required this.quality,
  });

  final DashaPeriod maha;
  final DashaPeriod antara;

  /// Links of the antara graha to the area.
  final Set<AreaLink> links;
  final double relevance;
  final double quality;

  PalapalaTone get tone => quality >= 1.5
      ? PalapalaTone.good
      : quality <= -0.5
          ? PalapalaTone.hard
          : PalapalaTone.mixed;
}

/// Gochara of slow grahas against one area's main house.
class AreaTransit {
  const AreaTransit({
    required this.guruHouse,
    required this.shaniHouse,
    required this.guruHelps,
    required this.shaniPresses,
  });

  final int guruHouse;
  final int shaniHouse;

  /// Guru transits or aspects the main house.
  final bool guruHelps;

  /// Shani transits or aspects the main house.
  final bool shaniPresses;
}

class ChartAnalysis {
  ChartAnalysis(this.h) : first = h.firstHouseRashi {
    final ravi = h.of(Graha.ravi).longitude;
    states = {
      for (final p in h.grahas)
        p.graha: GrahaState(
          position: p,
          dignity: dignityOf(p),
          asta: () {
            final orb = _astaOrb(p);
            if (orb == null) return false;
            final d = norm360(p.longitude - ravi);
            return (d > 180 ? 360 - d : d) < orb;
          }(),
          lordOf: [
            for (var n = 1; n <= 12; n++)
              if (rashiLord[(first + n - 1) % 12] == p.graha) n,
          ],
          aspects: [for (final o in drishtiOffsets(p.graha)) _plus(p.bhava, o)],
          conjunct: [
            for (final q in h.grahas)
              if (q.graha != p.graha && q.rashi == p.rashi) q.graha,
          ],
        ),
    };
  }

  final Horoscope h;

  /// Rashi of the first house (lagna, or Chandra rashi if time unknown).
  final int first;
  late final Map<Graha, GrahaState> states;

  GrahaState of(Graha g) => states[g]!;

  int rashiOfHouse(int n) => (first + n - 1) % 12;
  Graha lordOfHouse(int n) => rashiLord[rashiOfHouse(n)];

  List<Graha> inHouse(int n) => [
        for (final p in h.grahas)
          if (p.bhava == n) p.graha,
      ];

  List<Graha> aspecting(int n) => [
        for (final s in states.values)
          if (s.aspects.contains(n)) s.graha,
      ];

  /// Natal promise of an area. Positive is supportive.
  double areaScore(LifeArea a) {
    final mainUpachaya = upachaya.contains(a.house);
    var s = of(lordOfHouse(a.house)).score * 0.6;
    for (final g in inHouse(a.house)) {
      if (isBenefic(g)) {
        s += of(g).dignity == Dignity.neecha ? 0 : 1;
      } else {
        s += mainUpachaya ? 0.5 : -1;
      }
    }
    for (final g in aspecting(a.house)) {
      if (g == Graha.guru) s += 1;
      if ((g == Graha.shani || g == Graha.kuja) && !mainUpachaya) s -= 0.5;
    }
    for (final k in a.karakas) {
      s += of(k).score * 0.4;
    }
    for (final n in a.secondary) {
      s += of(lordOfHouse(n)).score * 0.25;
    }
    return s;
  }

  /// 1..5.
  int areaStars(LifeArea a) => (3 + areaScore(a) / 1.5).round().clamp(1, 5);

  PalapalaTone areaTone(LifeArea a) => switch (areaStars(a)) {
        >= 4 => PalapalaTone.good,
        3 => PalapalaTone.mixed,
        _ => PalapalaTone.hard,
      };

  Set<AreaLink> linksOf(Graha g, LifeArea a) {
    final s = of(g);
    return {
      if (s.lordOf.contains(a.house)) AreaLink.lordOfMain,
      if (s.lordOf.any(a.secondary.contains)) AreaLink.lordOfSecondary,
      if (s.bhava == a.house) AreaLink.inMain,
      if (a.karakas.contains(g)) AreaLink.karaka,
      if (s.aspects.contains(a.house)) AreaLink.aspectsMain,
    };
  }

  double _relevance(Set<AreaLink> links) {
    var r = 0.0;
    for (final l in links) {
      r += switch (l) {
        AreaLink.lordOfMain => 2,
        AreaLink.lordOfSecondary => 1,
        AreaLink.inMain => 1.5,
        AreaLink.karaka => 1,
        AreaLink.aspectsMain => 0.75,
      };
    }
    return r;
  }

  /// How well a graha will deliver its results in its dasha.
  double _quality(Graha g, LifeArea a) {
    final s = of(g);
    var q = s.score + (isBenefic(g) ? 0.5 : 0.0);
    // Lord of a dusthana that does not also rule the area: obstacles.
    final rulesArea = s.lordOf.contains(a.house) || s.lordOf.any(a.secondary.contains);
    if (!rulesArea && s.lordOf.isNotEmpty && s.lordOf.every(dusthana.contains)) q -= 1;
    return q;
  }

  /// Antara dasha periods in [from, from + years) that activate [a].
  List<AreaPeriod> areaPeriods(
    LifeArea a,
    DateTime from, {
    int years = 15,
    int max = 6,
  }) {
    final until = from.add(Duration(days: (years * 365.25).round()));
    final found = <AreaPeriod>[];
    for (final m in h.dasha) {
      if (!m.end.isAfter(from) || !m.start.isBefore(until)) continue;
      final mLinks = linksOf(m.graha, a);
      for (final x in m.antara) {
        if (!x.end.isAfter(from) || !x.start.isBefore(until)) continue;
        final links = linksOf(x.graha, a);
        final rA = _relevance(links);
        final rel = rA + 0.5 * _relevance(mLinks);
        if (rA < 1 || rel < 1.5) continue;
        found.add(AreaPeriod(
          maha: m,
          antara: x,
          links: links,
          relevance: rel,
          quality: _quality(x.graha, a) + 0.5 * _quality(m.graha, a),
        ));
      }
    }
    if (found.length > max) {
      found.sort((p, q) => q.relevance.compareTo(p.relevance));
      found.removeRange(max, found.length);
      found.sort((p, q) => p.antara.start.compareTo(q.antara.start));
    }
    return found;
  }

  AreaTransit transit(LifeArea a, Map<Graha, double> transits) {
    final gh = houseFrom(rashiOf(transits[Graha.guru]!), first);
    final sh = houseFrom(rashiOf(transits[Graha.shani]!), first);
    bool hits(int from, Graha g) =>
        from == a.house ||
        drishtiOffsets(g).any((o) => _plus(from, o) == a.house);
    return AreaTransit(
      guruHouse: gh,
      shaniHouse: sh,
      guruHelps: hits(gh, Graha.guru),
      shaniPresses: hits(sh, Graha.shani),
    );
  }

  /// Kuja in 1, 2, 4, 7, 8 or 12 counted from [firstRashi].
  bool kujaDoshaFrom(int firstRashi) =>
      const {1, 2, 4, 7, 8, 12}.contains(houseFrom(h.of(Graha.kuja).rashi, firstRashi));

  /// Lords of [a] and [b] are together, exchange rashi, or face each other.
  bool lordsConnected(int a, int b) {
    final la = of(lordOfHouse(a)), lb = of(lordOfHouse(b));
    if (la.graha == lb.graha) return true;
    if (la.position.rashi == lb.position.rashi) return true;
    final exchange = rashiLord[la.position.rashi] == lb.graha &&
        rashiLord[lb.position.rashi] == la.graha;
    return exchange ||
        (la.aspects.contains(lb.bhava) && lb.aspects.contains(la.bhava));
  }
}

/// Age in years at [t].
double ageAt(Horoscope h, DateTime t) =>
    t.difference(h.birthUtc).inDays / 365.25;
