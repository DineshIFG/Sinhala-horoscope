/// Rashi, graha saha nakath names (Sinhala) and the fixed tables the
/// calculation needs. Pure Dart: no Flutter, no sweph.
library;

enum Graha {
  ravi('රවි', 'ර', 6),
  chandra('චන්ද්‍ර', 'ච', 10),
  kuja('කුජ', 'කු', 7),
  budha('බුධ', 'බු', 17),
  guru('ගුරු', 'ගු', 16),
  shukra('සිකුරු', 'සි', 20),
  shani('ශනි', 'ශ', 19),
  rahu('රාහු', 'රා', 18),
  ketu('කේතු', 'කේ', 7);

  const Graha(this.si, this.short, this.dashaYears);

  /// Full Sinhala name.
  final String si;

  /// Short label for the kendaraya.
  final String short;

  /// Vimshottari maha dasha length in years.
  final int dashaYears;
}

/// Vimshottari order: Ketu, Shukra, Ravi, Chandra, Kuja, Rahu, Guru, Shani, Budha.
const List<Graha> vimshottariOrder = [
  Graha.ketu,
  Graha.shukra,
  Graha.ravi,
  Graha.chandra,
  Graha.kuja,
  Graha.rahu,
  Graha.guru,
  Graha.shani,
  Graha.budha,
];

const List<String> rashiSi = [
  'මේෂ',
  'වෘෂභ',
  'මිථුන',
  'කටක',
  'සිංහ',
  'කන්‍යා',
  'තුලා',
  'වෘශ්චික',
  'ධනු',
  'මකර',
  'කුම්භ',
  'මීන',
];

/// Rashi adhipathi (lord), index = rashi index.
const List<Graha> rashiLord = [
  Graha.kuja,
  Graha.shukra,
  Graha.budha,
  Graha.chandra,
  Graha.ravi,
  Graha.budha,
  Graha.shukra,
  Graha.kuja,
  Graha.guru,
  Graha.shani,
  Graha.shani,
  Graha.guru,
];

const List<String> nakathSi = [
  'අස්විද',
  'බෙරණ',
  'කැති',
  'රෙහෙණ',
  'මුවසිරස',
  'අද',
  'පුනාවස',
  'පුෂ',
  'අස්ලිස',
  'මා',
  'පුවපල්',
  'උත්‍රපල්',
  'හත',
  'සිත',
  'සා',
  'විසා',
  'අනුර',
  'දෙට',
  'මුල',
  'පුවසල',
  'උත්‍රසල',
  'සුවණ',
  'දෙනට',
  'සියාවස',
  'පුවපුටුප',
  'උත්‍රපුටුප',
  'රේවතී',
];

/// Nakath adhipathi: repeats the Vimshottari order three times.
Graha nakathLord(int nakathIndex) => vimshottariOrder[nakathIndex % 9];

const double nakathSpan = 360 / 27; // 13°20'
const double padaSpan = nakathSpan / 4; // 3°20'

/// Uchcha (exaltation) rashi; neecha is the opposite rashi.
const Map<Graha, int> uchchaRashi = {
  Graha.ravi: 0,
  Graha.chandra: 1,
  Graha.kuja: 9,
  Graha.budha: 5,
  Graha.guru: 3,
  Graha.shukra: 11,
  Graha.shani: 6,
};

/// Swakshethra (own) rashi.
const Map<Graha, List<int>> swaRashi = {
  Graha.ravi: [4],
  Graha.chandra: [3],
  Graha.kuja: [0, 7],
  Graha.budha: [2, 5],
  Graha.guru: [8, 11],
  Graha.shukra: [1, 6],
  Graha.shani: [9, 10],
};

/// Natural friendship: 1 friend, 0 neutral, -1 enemy.
const Map<Graha, Map<Graha, int>> grahaFriendship = {
  Graha.ravi: {Graha.chandra: 1, Graha.kuja: 1, Graha.guru: 1, Graha.budha: 0, Graha.shukra: -1, Graha.shani: -1},
  Graha.chandra: {Graha.ravi: 1, Graha.budha: 1, Graha.kuja: 0, Graha.guru: 0, Graha.shukra: 0, Graha.shani: 0},
  Graha.kuja: {Graha.ravi: 1, Graha.chandra: 1, Graha.guru: 1, Graha.shukra: 0, Graha.shani: 0, Graha.budha: -1},
  Graha.budha: {Graha.ravi: 1, Graha.shukra: 1, Graha.kuja: 0, Graha.guru: 0, Graha.shani: 0, Graha.chandra: -1},
  Graha.guru: {Graha.ravi: 1, Graha.chandra: 1, Graha.kuja: 1, Graha.shani: 0, Graha.budha: -1, Graha.shukra: -1},
  Graha.shukra: {Graha.budha: 1, Graha.shani: 1, Graha.kuja: 0, Graha.guru: 0, Graha.ravi: -1, Graha.chandra: -1},
  Graha.shani: {Graha.budha: 1, Graha.shukra: 1, Graha.guru: 0, Graha.ravi: -1, Graha.chandra: -1, Graha.kuja: -1},
};

double norm360(double d) {
  final r = d % 360;
  return r < 0 ? r + 360 : r;
}

int rashiOf(double siderealLongitude) =>
    norm360(siderealLongitude) ~/ 30;

int nakathOf(double siderealLongitude) =>
    (norm360(siderealLongitude) / nakathSpan).floor().clamp(0, 26);

int padaOf(double siderealLongitude) =>
    ((norm360(siderealLongitude) % nakathSpan) / padaSpan).floor().clamp(0, 3) +
    1;

/// "16° 05'" style degree text inside a rashi.
String degInRashi(double siderealLongitude) {
  final d = norm360(siderealLongitude) % 30;
  var deg = d.floor();
  var min = ((d - deg) * 60).round();
  if (min == 60) {
    deg += 1;
    min = 0;
  }
  return "$deg° ${min.toString().padLeft(2, '0')}'";
}
