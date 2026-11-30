/// Vimshottari maha dasha and antara dasha. Pure Dart.
library;

import 'constants.dart';

/// Length of a dasha year in days. Many Indian/Lankan programs use 365.25.
/// (Some use 360 savana days: change here if local astrologers differ.)
const double dashaYearDays = 365.25;

class DashaPeriod {
  DashaPeriod(this.graha, this.start, this.end, [this.antara = const []]);

  final Graha graha;
  final DateTime start;
  final DateTime end;

  /// Antara dasha list (empty for antara periods themselves).
  final List<DashaPeriod> antara;

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

DateTime _addYears(DateTime t, double years) => t.add(
      Duration(microseconds: (years * dashaYearDays * 864e8).round()),
    );

/// Balance of the first maha dasha at birth, in years.
double dashaBalanceYears(double moonSiderealLongitude) {
  final m = norm360(moonSiderealLongitude);
  final nak = nakathOf(m);
  final elapsed = (m - nak * nakathSpan) / nakathSpan; // 0..1
  return (1 - elapsed) * nakathLord(nak).dashaYears;
}

/// Full 120-year Vimshottari list starting from the dasha running at birth.
/// The first period's [start] is before birth (when that dasha "began").
List<DashaPeriod> vimshottari(double moonSiderealLongitude, DateTime birthUtc) {
  final m = norm360(moonSiderealLongitude);
  final nak = nakathOf(m);
  final first = nakathLord(nak);
  final elapsedFraction = (m - nak * nakathSpan) / nakathSpan;
  var start = _addYears(birthUtc, -elapsedFraction * first.dashaYears);
  final firstIdx = vimshottariOrder.indexOf(first);

  final result = <DashaPeriod>[];
  for (var i = 0; i < 9; i++) {
    final g = vimshottariOrder[(firstIdx + i) % 9];
    final end = _addYears(start, g.dashaYears.toDouble());
    result.add(DashaPeriod(g, start, end, _antara(g, start)));
    start = end;
  }
  return result;
}

List<DashaPeriod> _antara(Graha maha, DateTime mahaStart) {
  final idx = vimshottariOrder.indexOf(maha);
  var s = mahaStart;
  final list = <DashaPeriod>[];
  for (var i = 0; i < 9; i++) {
    final g = vimshottariOrder[(idx + i) % 9];
    final years = maha.dashaYears * g.dashaYears / 120;
    final e = _addYears(s, years);
    list.add(DashaPeriod(g, s, e));
    s = e;
  }
  return list;
}
