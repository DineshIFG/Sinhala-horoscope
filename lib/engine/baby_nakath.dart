/// Nakath for a new baby: naming, first rice, first haircut and first
/// letters, each searched in its traditional age window, plus the ganda
/// moola check. Pure Dart.
///
/// TODO(confirm with an astrologer): the age windows below follow common
/// custom (name after the 10th day, rice in the 5th-7th month, haircut
/// around the first birthday, letters around 3 years) and differ by family.
library;

import 'horoscope.dart';
import 'muhurta.dart';
import 'panchanga.dart';
import '../palapala/remedies.dart';

class BabyEvent {
  const BabyEvent(this.event, this.from, this.days, this.windows, {this.past = false});
  final MuhurtaEvent event;

  /// First local date searched, and how many days.
  final DateTime from;
  final int days;

  /// Best first (at most [babyTopN]).
  final List<MuhurtaWindow> windows;

  /// The age window is already over.
  final bool past;
}

class BabyNakathPlan {
  const BabyNakathPlan({required this.baby, required this.gandaMoola, required this.events});
  final Horoscope baby;
  final bool gandaMoola;
  final List<BabyEvent> events;
}

const int babyTopN = 5;

/// (event, days after birth the window starts, length in days).
const List<(MuhurtaEvent, int, int)> babyWindows = [
  (MuhurtaEvent.namaTabima, 10, 30),
  (MuhurtaEvent.bathKaweema, 150, 60),
  (MuhurtaEvent.kesKapeema, 330, 60),
  (MuhurtaEvent.akuru, 1065, 60),
];

/// [today]: local date. Windows already started are searched from tomorrow.
BabyNakathPlan babyNakath(Horoscope baby, DateTime today, PositionsAt pos, {LithaPlace place = const LithaPlace()}) {
  final i = baby.input;
  final birth = DateTime(i.year, i.month, i.day);
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final events = <BabyEvent>[];
  for (final (e, start, len) in babyWindows) {
    final s = DateTime(birth.year, birth.month, birth.day + start);
    final end = DateTime(s.year, s.month, s.day + len);
    if (!end.isAfter(tomorrow)) {
      events.add(BabyEvent(e, s, len, const [], past: true));
      continue;
    }
    final from = s.isBefore(tomorrow) ? tomorrow : s;
    final days = end.difference(from).inDays;
    var w = findMuhurta(e, from, days, pos, people: [baby], place: place);
    // Too strict with the baby's tara / chandra bala: fall back to the
    // almanac alone so there is always something to show.
    if (w.isEmpty) w = findMuhurta(e, from, days, pos, place: place);
    // Best window of each day, so the list offers different days.
    final seen = <DateTime>{};
    final best = [for (final x in w) if (seen.add(x.day)) x];
    events.add(BabyEvent(e, from, days, best.take(babyTopN).toList()));
  }
  return BabyNakathPlan(
    baby: baby,
    gandaMoola: isGandaMoola(baby.janmaNakath, baby.janmaPada),
    events: events,
  );
}
