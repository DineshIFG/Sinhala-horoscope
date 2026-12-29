/// Lucky colour and number of a day for each lagna, from where the grahas
/// are that day. Pure Dart.
///
/// Every graha gets points for the day:
///  - it rules the weekday, today's nakath or Chandra's rashi today;
///  - it is a friend (or an enemy) of the lagna's lord;
///  - it stands in a good gochara house counted from the lagna;
///  - it is in its uchcha, own or neecha rashi.
/// The strongest graha gives the colour. The number is picked the same way,
/// but follows the nakath a little more than the weekday, and Rahu and Ketu can give
/// it too. Two days in a row never get the same colour or the same number.
///
/// TODO(confirm the points with an astrologer).
library;

import '../engine/constants.dart';
import '../engine/panchanga.dart' show PositionsAt, weekdayLord;

/// Grahas that have a colour (Rahu and Ketu only give numbers).
const List<Graha> _colourGrahas = [
  Graha.ravi, Graha.chandra, Graha.kuja, Graha.budha, Graha.guru, Graha.shukra, Graha.shani, //
];

/// Good gochara houses of each graha.
const Map<Graha, Set<int>> _goodHouses = {
  Graha.ravi: {3, 6, 10, 11},
  Graha.chandra: {1, 3, 6, 7, 10, 11},
  Graha.kuja: {3, 6, 11},
  Graha.budha: {2, 4, 6, 8, 10, 11},
  Graha.guru: {2, 5, 7, 9, 11},
  Graha.shukra: {1, 2, 3, 4, 5, 8, 9, 11, 12},
  Graha.shani: {3, 6, 11},
  Graha.rahu: {3, 6, 11},
  Graha.ketu: {3, 6, 11},
};

/// Days since 1970 for a local date: the counter that picks today's wording.
int dayNumber(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

/// The grahas on one date (about noon in Sri Lanka, like the daily palapala).
class _Sky {
  _Sky(this.day, PositionsAt pos) : at = pos(DateTime.utc(day.year, day.month, day.day, 6, 30));
  final DateTime day;
  final Map<Graha, double> at;

  int _points(Graha g, int lagna, {required int weekday, required int nakath}) {
    final moon = at[Graha.chandra]!;
    final lord = rashiLord[lagna];
    final rashi = rashiOf(at[g]!);
    var p = 0;
    if (g == weekdayLord[day.weekday]) p += weekday;
    if (g == nakathLord(nakathOf(moon))) p += nakath;
    if (g == rashiLord[rashiOf(moon)]) p += 2;
    p += 2 * (g == lord ? 1 : grahaFriendship[lord]?[g] ?? 0);
    p += _goodHouses[g]!.contains((rashi - lagna + 12) % 12 + 1) ? 5 : -2;
    final uchcha = uchchaRashi[g];
    if (uchcha == rashi) {
      p += 2;
    } else if (uchcha != null && (uchcha + 6) % 12 == rashi) {
      p -= 2;
    } else if (swaRashi[g]?.contains(rashi) ?? false) {
      p += 1;
    }
    return p;
  }

  Graha _strongest(List<Graha> from, int lagna, Set<Graha> skip, {required int weekday, required int nakath}) {
    Graha? best;
    var top = 0;
    for (final g in from) {
      if (skip.contains(g)) continue;
      final p = _points(g, lagna, weekday: weekday, nakath: nakath);
      if (best == null || p > top) {
        best = g;
        top = p;
      }
    }
    return best!;
  }

  Graha colour(int lagna, [Set<Graha> skip = const {}]) =>
      _strongest(_colourGrahas, lagna, skip, weekday: 5, nakath: 4);

  Graha number(int lagna, [Set<Graha> skip = const {}]) =>
      _strongest(Graha.values, lagna, skip, weekday: 4, nakath: 5);
}

/// The lucky grahas of one date. Make one per date and ask it for each lagna.
class LuckyDay {
  LuckyDay(DateTime day, PositionsAt pos)
      : _sky = _Sky(day, pos),
        // Every second day skips what the days on both sides of it get. That
        // keeps neighbours different without working back through all the
        // days before.
        _besides = dayNumber(day).isOdd
            ? [
                for (final n in const [-1, 1]) _Sky(DateTime(day.year, day.month, day.day + n), pos),
              ]
            : const [];

  final _Sky _sky;
  final List<_Sky> _besides;

  Graha colourGraha(int lagna) => _sky.colour(lagna, {for (final s in _besides) s.colour(lagna)});
  Graha numberGraha(int lagna) => _sky.number(lagna, {for (final s in _besides) s.number(lagna)});
}
