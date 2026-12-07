/// What to notify and when (pure Dart, so it can be tested): the morning
/// palapala for the next days, the day before a poya, and the day before
/// Shani / Guru / Rahu change rashi.
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../palapala/daily.dart';
import '../palapala/year_ahead.dart';

class PlannedNotification {
  const PlannedNotification({required this.id, required this.at, required this.title, required this.body});
  final int id;

  /// Local wall-clock time (in the litha place's time zone).
  final DateTime at;
  final String title;
  final String body;
}

String _stars(int n) => '★' * n + '☆' * (5 - n);

/// [now] is local wall-clock time. [h] is the main saved horoscope, if any.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required PositionsAt pos,
  Horoscope? h,
  LithaPlace place = const LithaPlace(),
  int dailyHour = 7,
  int days = 7,
  bool daily = true,
  bool events = true,
}) {
  final out = <PlannedNotification>[];
  final today = DateTime(now.year, now.month, now.day);

  if (daily) {
    for (var i = 0; i < days; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      final at = DateTime(day.year, day.month, day.day, dailyHour);
      if (!at.isAfter(now)) continue;
      final p = panchanga(day, pos, place: place);
      final noon = pos(DateTime.utc(day.year, day.month, day.day, 6, 30));
      final mr = rashiOf(noon[Graha.chandra]!);
      final lithaLine = '${tithiName(p.tithi)}, ${nakathSi[p.nakath]} නැකත. '
          'රාහු කාලය ${hm(place, p.rahuKalaya.start)}-${hm(place, p.rahuKalaya.end)}.';
      if (h != null) {
        final r = dailyPersonal(h, mr, nakathOf(noon[Graha.chandra]!));
        out.add(PlannedNotification(
          id: 100 + i,
          at: at,
          title: '${h.input.name.isEmpty ? 'ඔබේ' : '${h.input.name} ගේ'} අද  ${_stars(r.stars)}',
          body: '${r.text.split('. ').first}. $lithaLine',
        ));
      } else {
        out.add(PlannedNotification(id: 100 + i, at: at, title: 'අද ලිත', body: lithaLine));
      }
    }
  }

  if (events) {
    var n = 0;
    for (final (day, name) in poyaDays(today, 45, pos, place: place)) {
      final at = DateTime(day.year, day.month, day.day - 1, 18);
      if (!at.isAfter(now)) continue;
      out.add(PlannedNotification(id: 300 + n++, at: at, title: 'හෙට $name', body: 'හෙට $name දිනයයි.'));
    }
    if (h != null) {
      final y = yearAhead(h, DateTime.utc(today.year, today.month, today.day), pos);
      var k = 0;
      for (final c in y.changes) {
        final local = localTime(place, c.date);
        final at = DateTime(local.year, local.month, local.day - 1, 8);
        if (!at.isAfter(now) || at.difference(now).inDays > 60) continue;
        out.add(PlannedNotification(id: 200 + k++, at: at, title: 'ග්‍රහ මාරුවක්: ${c.graha.si}', body: c.si));
      }
    }
  }
  return out;
}
