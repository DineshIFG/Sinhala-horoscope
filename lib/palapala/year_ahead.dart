/// Next 12 months palapala ("ලබන වසර"): month by month gochara (transits)
/// of Shani, Guru, Rahu, Kuja and Ravi counted from the Chandra rashi, the
/// running dasha / antara, Shani apala periods and the dates the slow
/// grahas change rashi (graha maaru). Pure Dart: positions come from a
/// function, so tests can use made-up positions.
///
/// TODO(confirm with an astrologer): good houses follow the common gochara
/// rules (Guru 2 5 7 9 11, Shani / Rahu / Kuja 3 6 11, Ravi 3 6 10 11).
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';

export '../engine/panchanga.dart' show PositionsAt;

import '../engine/panchanga.dart' show PositionsAt;

class MonthForecast {
  const MonthForecast({
    required this.start,
    required this.stars,
    required this.maha,
    required this.antara,
    required this.notes,
  });

  /// First day of the month (UTC midnight).
  final DateTime start;

  /// 1 (hard) .. 5 (very good).
  final int stars;
  final Graha? maha;
  final Graha? antara;

  /// Short Sinhala lines for this month.
  final List<String> notes;
}

class GrahaMaaru {
  const GrahaMaaru({
    required this.graha,
    required this.date,
    required this.toRashi,
    required this.house,
    required this.good,
  });
  final Graha graha;
  final DateTime date;
  final int toRashi;

  /// House of the new rashi counted from the Chandra rashi (1..12).
  final int house;
  final bool good;

  String get si => '${graha.si} ${rashiSi[toRashi]} රාශියට මාරු වේ (ඔබේ චන්ද්‍ර රාශියෙන් $house වන තැන). '
      '${good ? 'ඔබට සුබ මාරුවකි.' : _hardWords[graha] ?? 'මඳක් සැලකිලිමත් වන්න.'}';
}

const Map<Graha, String> _hardWords = {
  Graha.shani: 'වැඩ බර හා ප්‍රමාද ගැන ඉවසීමෙන් සිටින්න.',
  Graha.guru: 'ගුරුගේ ආධාරය අඩු නිසා ලොකු තීරණ හොඳින් සලකා ගන්න.',
  Graha.rahu: 'අනපේක්ෂිත වෙනස්කම් හා රැවටීම් ගැන සැලකිලිමත් වන්න.',
};

class YearAhead {
  const YearAhead({required this.months, required this.changes});
  final List<MonthForecast> months;
  final List<GrahaMaaru> changes;
}

const _good = <Graha, Set<int>>{
  Graha.guru: {2, 5, 7, 9, 11},
  Graha.shani: {3, 6, 11},
  Graha.rahu: {3, 6, 11},
  Graha.kuja: {3, 6, 11},
  Graha.ravi: {3, 6, 10, 11},
};

const _beneficAntara = {Graha.guru, Graha.shukra, Graha.budha, Graha.chandra};

int _house(double lon, int moonRashi) => (rashiOf(lon) - moonRashi + 12) % 12 + 1;

/// Shani apala name for a house from Chandra, or null.
String? shaniApala(int house) => switch (house) {
      12 || 1 || 2 => 'ඒරාෂ්ටක ශනි (සාඩේසාති)',
      4 => 'අර්ධාෂ්ටක ශනි',
      8 => 'අෂ්ටම ශනි',
      _ => null,
    };

YearAhead yearAhead(Horoscope h, DateTime fromUtc, PositionsAt positionsAt) {
  final moon = h.of(Graha.chandra).rashi;
  final months = <MonthForecast>[];
  var m = DateTime.utc(fromUtc.year, fromUtc.month);
  for (var k = 0; k < 12; k++) {
    final mid = m.add(const Duration(days: 14));
    final pos = positionsAt(mid);
    int hs(Graha g) => _house(pos[g]!, moon);
    bool good(Graha g) => _good[g]!.contains(hs(g));

    var score = 3.0;
    final notes = <String>[];

    if (good(Graha.guru)) {
      score += 1;
      notes.add('ගුරු සුබ තැනක: මුදල්, විවාහ යෝජනා, උසස්වීම් සඳහා හොඳ කාලයකි.');
    } else if ({8, 12}.contains(hs(Graha.guru))) {
      score -= 0.5;
    }

    final apala = shaniApala(hs(Graha.shani));
    if (apala != null) {
      score -= 1;
      notes.add('$apala කාලය: වැඩ බර, වියදම් හා සෞඛ්‍යය ගැන සැලකිලිමත් වන්න.');
    } else if (good(Graha.shani)) {
      score += 1;
      notes.add('ශනි සුබ තැනක: මහන්සියට හොඳ ප්‍රතිඵල ලැබේ.');
    }

    if (good(Graha.rahu)) score += 0.5;
    if ({1, 8}.contains(hs(Graha.rahu))) {
      score -= 0.5;
      notes.add('රාහු නිසා අනපේක්ෂිත වෙනස්කම් ඇති විය හැක; ලොකු අවදානම් ගන්න එපා.');
    }

    if (good(Graha.kuja)) {
      score += 0.5;
      notes.add('කුජ සුබයි: උත්සාහයට ජය, තරඟවලින් ඉදිරියට යයි.');
    } else if ({1, 4, 7, 8, 12}.contains(hs(Graha.kuja))) {
      score -= 0.5;
      notes.add('කුජ නිසා ඉක්මනට තරහ යන්න පුළුවන්. ඉවසීමෙන් ඉන්න, ගමන් බිමන් වලදී පරිස්සම් වෙන්න.');
    }

    if (good(Graha.ravi)) {
      score += 0.5;
      notes.add('රවි සුබයි: රැකියාවේ පිළිගැනීම හා නිලධාරීන්ගේ සහය.');
    }

    final maha = h.mahaAt(mid);
    final antara = h.antaraAt(mid);
    if (antara != null) {
      if (_beneficAntara.contains(antara.graha)) score += 0.5;
      if (!antara.start.isBefore(m) && antara.start.isBefore(DateTime.utc(m.year, m.month + 1))) {
        notes.add('මේ මාසයේ ${antara.graha.si} අන්තර් දශාව පටන් ගනී.');
      }
    }
    if (notes.isEmpty) notes.add('සාමාන්‍ය මාසයකි. විශේෂ බාධා නැත.');

    months.add(MonthForecast(
      start: m,
      stars: score.round().clamp(1, 5),
      maha: maha?.graha,
      antara: antara?.graha,
      notes: notes,
    ));
    m = DateTime.utc(m.year, m.month + 1);
  }

  // Graha maaru: check each day for a rashi change of the slow grahas.
  final changes = <GrahaMaaru>[];
  const slow = [Graha.shani, Graha.guru, Graha.rahu];
  final start = DateTime.utc(fromUtc.year, fromUtc.month);
  final end = DateTime.utc(start.year + 1, start.month);
  var prev = positionsAt(start);
  for (var d = start.add(const Duration(days: 1)); d.isBefore(end); d = d.add(const Duration(days: 1))) {
    final now = positionsAt(d);
    for (final g in slow) {
      final r = rashiOf(now[g]!);
      if (r != rashiOf(prev[g]!)) {
        final house = _house(now[g]!, moon);
        changes.add(GrahaMaaru(graha: g, date: d, toRashi: r, house: house, good: _good[g]!.contains(house)));
      }
    }
    prev = now;
  }
  return YearAhead(months: months, changes: changes);
}

const List<String> monthSi = [
  'ජනවාරි', 'පෙබරවාරි', 'මාර්තු', 'අප්‍රේල්', 'මැයි', 'ජූනි',
  'ජූලි', 'අගෝස්තු', 'සැප්තැම්බර්', 'ඔක්තෝබර්', 'නොවැම්බර්', 'දෙසැම්බර්',
];
