/// Extra birth details that a Sri Lankan hadahana usually shows:
/// sunrise and ishta kalaya (in ghati / vinadi), the Sinhala weekday
/// (the day starts at sunrise), shaka warsha and ravi masaya, the dasha
/// balance at birth, and a lagna sandhi warning. Pure Dart.
///
/// TODO(confirm with an astrologer): sunrise is taken when the top edge of
/// the sun appears, with normal refraction (-0.833°). Some lithas use the
/// centre of the sun, which is about a minute later.
library;

import 'dart:math' as math;

import 'constants.dart';
import 'dasha.dart';
import 'horoscope.dart';

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// Sunrise in UTC on the local calendar day [year]-[month]-[day] at a place
/// ([lat], [lon] in degrees, east positive). NOAA solar position formulas,
/// accurate to about a minute. Null where the sun does not rise that day.
DateTime? sunriseUtc(int year, int month, int day, double lat, double lon) =>
    _sunEventUtc(year, month, day, lat, lon, rise: true);

/// Sunset in UTC, same conventions as [sunriseUtc].
DateTime? sunsetUtc(int year, int month, int day, double lat, double lon) =>
    _sunEventUtc(year, month, day, lat, lon, rise: false);

DateTime? _sunEventUtc(int year, int month, int day, double lat, double lon, {required bool rise}) {
  final day0 = DateTime.utc(year, month, day);
  // Sunrise is before solar noon (hour angle -ha), sunset after it (+ha).
  final sign = rise ? -1 : 1;
  // Two passes: the second uses the sun's position at the first estimate.
  var minutes = 720 - 4 * lon + sign * 360; // rough guess: noon -/+ 6 hours
  for (var pass = 0; pass < 2; pass++) {
    final t = day0.add(Duration(seconds: (minutes * 60).round()));
    final jd = t.millisecondsSinceEpoch / 864e5 + 2440587.5;
    final c = (jd - 2451545) / 36525; // Julian centuries

    final l0 = (280.46646 + c * (36000.76983 + c * 0.0003032)) % 360;
    final m = 357.52911 + c * (35999.05029 - 0.0001537 * c);
    final e = 0.016708634 - c * (0.000042037 + 0.0000001267 * c);
    final eqCtr = math.sin(_rad(m)) * (1.914602 - c * (0.004817 + 0.000014 * c)) +
        math.sin(_rad(2 * m)) * (0.019993 - 0.000101 * c) +
        math.sin(_rad(3 * m)) * 0.000289;
    final omega = 125.04 - 1934.136 * c;
    final lambda = l0 + eqCtr - 0.00569 - 0.00478 * math.sin(_rad(omega));
    final eps0 = 23 + (26 + (21.448 - c * (46.815 + c * (0.00059 - c * 0.001813))) / 60) / 60;
    final eps = eps0 + 0.00256 * math.cos(_rad(omega));
    final decl = _deg(math.asin(math.sin(_rad(eps)) * math.sin(_rad(lambda))));

    final y = math.pow(math.tan(_rad(eps / 2)), 2).toDouble();
    final eqTime = 4 *
        _deg(y * math.sin(2 * _rad(l0)) -
            2 * e * math.sin(_rad(m)) +
            4 * e * y * math.sin(_rad(m)) * math.cos(2 * _rad(l0)) -
            0.5 * y * y * math.sin(4 * _rad(l0)) -
            1.25 * e * e * math.sin(2 * _rad(m)));

    final cosHa = (math.cos(_rad(90.833)) -
            math.sin(_rad(lat)) * math.sin(_rad(decl))) /
        (math.cos(_rad(lat)) * math.cos(_rad(decl)));
    if (cosHa.abs() > 1) return null;
    final ha = _deg(math.acos(cosHa));
    minutes = 720 - 4 * (lon - sign * ha) - eqTime;
  }
  return day0.add(Duration(seconds: (minutes * 60).round()));
}

/// Ishta kalaya: time from the sunrise of the Sinhala day of birth to the
/// birth. 1 ghati (පැය) = 24 minutes, 1 vinadi (විනාඩි) = 24 seconds.
class IshtaKalaya {
  const IshtaKalaya({required this.sunriseUtc, required this.sinceSunrise});

  final DateTime sunriseUtc;
  final Duration sinceSunrise;

  double get _vinadiTotal => sinceSunrise.inSeconds / 24;
  int get ghati => _vinadiTotal ~/ 60;
  int get vinadi => (_vinadiTotal % 60).floor();

  /// Clock hours and minutes after sunrise.
  int get hours => sinceSunrise.inMinutes ~/ 60;
  int get minutes => sinceSunrise.inMinutes % 60;
}

/// Ishta kalaya for a birth. Null when the birth time is unknown or the sun
/// does not rise at that place and date.
IshtaKalaya? ishtaKalaya(BirthInput i) {
  if (!i.timeKnown) return null;
  final birth = i.toUtc();
  var rise = sunriseUtc(i.year, i.month, i.day, i.lat, i.lon);
  if (rise == null) return null;
  if (birth.isBefore(rise)) {
    // Born before sunrise: still the previous Sinhala day.
    final prev = DateTime.utc(i.year, i.month, i.day).subtract(const Duration(days: 1));
    rise = sunriseUtc(prev.year, prev.month, prev.day, i.lat, i.lon);
    if (rise == null) return null;
  }
  return IshtaKalaya(sunriseUtc: rise, sinceSunrise: birth.difference(rise));
}

/// Weekday of birth the Sri Lankan way (1 Monday .. 7 Sunday): the day
/// starts at sunrise, so a birth before sunrise counts as the previous day.
int sinhalaWeekday(BirthInput i) {
  var d = DateTime.utc(i.year, i.month, i.day);
  if (i.timeKnown) {
    final rise = sunriseUtc(i.year, i.month, i.day, i.lat, i.lon);
    final before = rise != null ? i.toUtc().isBefore(rise) : i.hour < 6;
    if (before) d = d.subtract(const Duration(days: 1));
  }
  return d.weekday;
}

const List<String> weekdaySi = [
  '', 'සඳුදා', 'අඟහරුවාදා', 'බදාදා', 'බ්‍රහස්පතින්දා', 'සිකුරාදා', 'සෙනසුරාදා', 'ඉරිදා',
];

/// Shaka warsha. The year changes at the Sinhala-Hindu new year, when Ravi
/// enters Mesha (around 14 April). Shaka = Gregorian year - 78 after that,
/// - 79 before it.
int shakaWarsha(Horoscope h) {
  final i = h.input;
  final raviRashi = h.of(Graha.ravi).rashi;
  // Jan-Apr with Ravi still in Dhanu .. Meena: before the new year.
  final beforeNewYear = i.month <= 4 && raviRashi >= 8;
  return i.year - (beforeNewYear ? 79 : 78);
}

/// Ravi masaya: the rashi Ravi is in (the solar month), e.g. "Vrushabha".
String raviMasaya(Horoscope h) => rashiSi[h.of(Graha.ravi).rashi];

/// Balance of the maha dasha running at birth.
class DashaShesha {
  const DashaShesha(this.graha, this.years, this.months, this.days);
  final Graha graha;
  final int years, months, days;

  String get si => '${graha.si} මහ දශාවේ ඉතිරි කාලය: '
      'අවුරුදු $years, මාස $months, දින $days';
}

DashaShesha dashaShesha(Horoscope h) {
  final first = h.dasha.first;
  final days = first.end.difference(h.birthUtc).inSeconds / 86400;
  final yearsF = days / dashaYearDays;
  final y = yearsF.floor();
  final monthsF = (yearsF - y) * 12;
  final m = monthsF.floor();
  final d = ((monthsF - m) * dashaYearDays / 12).floor();
  return DashaShesha(first.graha, y, m, d);
}

/// Lagna sandhi: lagna within [limitDeg] of the edge of a rashi. A small
/// error in the birth time could then change the lagna.
class LagnaSandhi {
  const LagnaSandhi({required this.degFromEdge, required this.nextRashi});

  /// Degrees from the nearest rashi edge.
  final double degFromEdge;

  /// The rashi on the other side of that edge.
  final int nextRashi;

  /// Rough minutes of birth time that would move the lagna over the edge
  /// (the lagna moves about 1° every 4 minutes on average).
  int get approxMinutes => math.max(1, (degFromEdge * 4).round());

  String get si => 'ලග්නය රාශි මායිමට ඉතා ළඟයි. උපන් වේලාව ආසන්න වශයෙන් '
      'විනාඩි $approxMinutes ක් පමණ වෙනස් නම් ලග්නය ${rashiSi[nextRashi]} '
      'විය හැක. උපන් වේලාව හොඳින් තහවුරු කරගන්න.';
}

LagnaSandhi? lagnaSandhi(Horoscope h, {double limitDeg = 1}) {
  final l = h.lagnaLongitude;
  if (l == null) return null;
  final inRashi = l % 30;
  final r = rashiOf(l);
  if (inRashi < limitDeg) {
    return LagnaSandhi(degFromEdge: inRashi, nextRashi: (r + 11) % 12);
  }
  if (30 - inRashi < limitDeg) {
    return LagnaSandhi(degFromEdge: 30 - inRashi, nextRashi: (r + 1) % 12);
  }
  return null;
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Local clock time of [utc] in the birth time zone, as HH:mm.
String localHm(BirthInput i, DateTime utc) {
  final offset = i.toUtc().difference(
      DateTime.utc(i.year, i.month, i.day, i.hour, i.minute));
  final local = utc.subtract(offset);
  return '${_two(local.hour)}:${_two(local.minute)}';
}

/// One-line Sinhala texts for screens and the PDF.
String ishtaKalayaSi(IshtaKalaya k) =>
    'පැය ${k.ghati} විනාඩි ${k.vinadi}  (සූර්යෝදයේ සිට ${k.hours}h ${_two(k.minutes)}m)';
