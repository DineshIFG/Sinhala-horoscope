/// Subha nakath finder (muhurta): good days and day-time windows for an
/// event, from the panchanga (tithi, nakath, yoga, karana, weekday, hora,
/// Rahu kalaya) and, when a horoscope is given, its tara bala and chandra
/// bala. Pure Dart.
///
/// TODO(confirm with an astrologer): the nakath / weekday lists per event
/// follow common muhurta tables. A Sri Lankan nakath also fixes the lagna
/// to the minute, which this does not do: the result is a short list to take
/// to an astrologer, not the final nakath.
library;

import 'constants.dart';
import 'horoscope.dart';
import 'panchanga.dart';

enum MuhurtaEvent {
  vivaha('මංගල උත්සවය', {3, 4, 9, 11, 12, 14, 16, 18, 20, 25, 26}, {1, 3, 4, 5}),
  griha('නව නිවසට යාම', {3, 4, 11, 13, 16, 20, 22, 23, 25, 26}, {1, 3, 4, 5}),
  wahana('වාහනයක් ගැනීම', {0, 3, 4, 6, 7, 12, 13, 14, 16, 21, 22, 23, 26}, {1, 3, 4, 5}),
  wyaparaya('ව්‍යාපාරයක් ඇරඹීම', {0, 3, 4, 7, 11, 12, 13, 16, 20, 21, 25, 26}, {3, 4, 5}),
  gaman('දුර ගමනක්', {0, 4, 6, 7, 12, 16, 21, 22, 26}, {1, 3, 4, 5}),
  akuru('අකුරු කියවීම / අධ්‍යාපනය', {0, 4, 6, 7, 12, 13, 14, 21, 22, 23, 26}, {3, 4, 5});

  const MuhurtaEvent(this.si, this.nakath, this.weekdays);
  final String si;

  /// Good nakath (0 Aswida .. 26 Revathi).
  final Set<int> nakath;

  /// Good weekdays (1 Monday .. 7 Sunday).
  final Set<int> weekdays;
}

/// Rikta tithi (4, 9, 14 of each paksha) and amavaka are avoided.
const Set<int> riktaTithi = {3, 8, 13, 18, 23, 28, 29};

/// Good tara (count from the janma nakath).
const Set<int> goodTara = {2, 4, 6, 8, 9};

/// Good houses of the day's Chandra from the janma Chandra rashi.
const Set<int> goodChandraBala = {1, 3, 6, 7, 10, 11};

class MuhurtaWindow {
  const MuhurtaWindow({
    required this.day,
    required this.span,
    required this.score,
    required this.reasons,
    required this.nakath,
    required this.tithi,
  });

  /// Local date.
  final DateTime day;
  final TimeSpan span; // UTC
  final int score;
  final List<String> reasons;
  final int nakath, tithi;
}

/// Good windows for [event] in [days] days from [from] (local date), best
/// first. [people]: horoscopes whose tara / chandra bala must also be good.
List<MuhurtaWindow> findMuhurta(
  MuhurtaEvent event,
  DateTime from,
  int days,
  PositionsAt pos, {
  List<Horoscope> people = const [],
  LithaPlace place = const LithaPlace(),
}) {
  final out = <MuhurtaWindow>[];
  for (var i = 0; i < days; i++) {
    final day = DateTime(from.year, from.month, from.day + i);
    if (!event.weekdays.contains(day.weekday)) continue;
    final p = panchanga(day, pos, place: place);
    if (p.poya != null && event == MuhurtaEvent.vivaha) continue; // no weddings on poya
    for (final hora in p.horas) {
      if (!hora.subha) continue;
      // Skip any part that overlaps Rahu kalaya.
      final r = p.rahuKalaya;
      if (hora.span.start.isBefore(r.end) && r.start.isBefore(hora.span.end)) continue;
      final mid = hora.span.start.add(hora.span.end.difference(hora.span.start) ~/ 2);
      final x = pos(mid);
      final moon = x[Graha.chandra]!;
      final nak = nakathOf(moon);
      final tithi = tithiAt(x);
      if (!event.nakath.contains(nak)) continue;
      if (riktaTithi.contains(tithi)) continue;
      if (badYogas.contains(yogaAt(x))) continue;
      if (isVishti(karanaAt(x))) continue;

      var score = 3;
      final reasons = <String>[
        '${nakathSi[nak]} නැකත',
        tithiName(tithi),
        '${hora.lord.si} හෝරාව',
      ];
      var ok = true;
      for (final h in people) {
        final tara = (nak - h.janmaNakath + 27) % 27 % 9 + 1;
        final cb = (rashiOf(moon) - h.of(Graha.chandra).rashi + 12) % 12 + 1;
        if (!goodTara.contains(tara) || !goodChandraBala.contains(cb)) {
          ok = false;
          break;
        }
        score += 1;
      }
      if (!ok) continue;
      if (people.isNotEmpty) reasons.add('තාරා බලය හා චන්ද්‍ර බලය හොඳයි');
      if (tithi < 15) score += 1; // pura paksha (waxing moon)
      if (hora.lord == Graha.guru || hora.lord == Graha.shukra) score += 1;
      out.add(MuhurtaWindow(day: day, span: hora.span, score: score, reasons: reasons, nakath: nak, tithi: tithi));
    }
  }
  out.sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : a.span.start.compareTo(b.span.start));
  return out;
}
