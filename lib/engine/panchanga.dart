/// Litha / panchanga for a day at a place: tithi, nakatha, yoga, karana,
/// weekday, sunrise and sunset, Rahu kalaya, the day's horas and poya days.
/// Pure Dart: Sun and Moon positions come from a [PositionsAt] function
/// (Swiss Ephemeris in the app, made-up positions in tests).
///
/// TODO(confirm with an astrologer / the official litha):
/// - poya is taken as the day on which the purnima tithi is running at
///   sunset (matches all 12 poya days of 2025); the official calendar of the
///   Department of Buddhist Affairs is the final word.
/// - Sinhala names of tithi, yoga and karana.
library;

import 'package:timezone/timezone.dart' as tz;

import 'birth_details.dart';
import 'constants.dart';
import 'horoscope.dart';

typedef PositionsAt = Map<Graha, double> Function(DateTime utc);

/// Place for the litha. Default: Colombo.
class LithaPlace {
  const LithaPlace({
    this.name = 'කොළඹ',
    this.lat = 6.9271,
    this.lon = 79.8612,
    this.timeZone = 'Asia/Colombo',
  });
  final String name;
  final double lat, lon;
  final String timeZone;
}

const List<String> tithiSi = [
  'පෑළවිය', 'දියවක', 'තියවක', 'චතුර්ථිය', 'පංචමිය', 'ෂෂ්ඨිය', 'සප්තමිය', 'අටවක',
  'නවමිය', 'දසමිය', 'එකොළොස්වක', 'දොළොස්වක', 'තෙළෙස්වක', 'තුදුස්වක', 'පසළොස්වක',
];

const List<String> yogaSi = [
  'විෂ්කම්භ', 'ප්‍රීති', 'ආයුෂ්මාන්', 'සෞභාග්‍ය', 'ශෝභන', 'අතිගණ්ඩ', 'සුකර්ම', 'ධෘති', 'ශූල',
  'ගණ්ඩ', 'වෘද්ධි', 'ධ්‍රැව', 'ව්‍යාඝාත', 'හර්ෂණ', 'වජ්‍ර', 'සිද්ධි', 'ව්‍යතීපාත', 'වරීයාන්',
  'පරිඝ', 'ශිව', 'සිද්ධ', 'සාධ්‍ය', 'ශුභ', 'ශුක්ල', 'බ්‍රහ්ම', 'ඉන්ද්‍ර', 'වෛධෘති',
];

/// Yogas usually avoided for good work.
const Set<int> badYogas = {0, 5, 8, 9, 12, 14, 16, 18, 26};

const List<String> _movableKarana = ['බව', 'බාලව', 'කෞලව', 'තෛතිල', 'ගර', 'වණිජ', 'විෂ්ටි'];

/// Karana name for karana number 0..59 of the lunar month.
String karanaSi(int k) {
  if (k == 0) return 'කිංස්තුඝ්න';
  if (k >= 57) return const ['ශකුනි', 'චතුෂ්පාද', 'නාග'][k - 57];
  return _movableKarana[(k - 1) % 7];
}

/// Vishti (bhadra) karana is avoided for good work.
bool isVishti(int k) => k > 0 && k < 57 && (k - 1) % 7 == 6;

double _elong(Map<Graha, double> p) => norm360(p[Graha.chandra]! - p[Graha.ravi]!);

/// Tithi 0..29 (0-14 pura / shukla, 15-29 ava / krishna).
int tithiAt(Map<Graha, double> p) => (_elong(p) / 12).floor() % 30;
int karanaAt(Map<Graha, double> p) => (_elong(p) / 6).floor() % 60;
int yogaAt(Map<Graha, double> p) =>
    (norm360(p[Graha.chandra]! + p[Graha.ravi]!) / (360 / 27)).floor() % 27;

String tithiName(int t) {
  if (t == 29) return 'අව අමාවක';
  return '${t < 15 ? 'පුර' : 'අව'} ${tithiSi[t % 15]}';
}

/// First moment after [from] (up to [maxHours]) when [value] changes,
/// found by stepping and then halving to about one minute.
DateTime? nextChange(DateTime from, int Function(DateTime) value, {int maxHours = 36}) {
  final v0 = value(from);
  var lo = from;
  DateTime? hi;
  for (var h = 1; h <= maxHours; h++) {
    final t = from.add(Duration(hours: h));
    if (value(t) != v0) {
      hi = t;
      break;
    }
    lo = t;
  }
  if (hi == null) return null;
  while (hi!.difference(lo).inSeconds > 60) {
    final mid = lo.add(Duration(seconds: hi.difference(lo).inSeconds ~/ 2));
    if (value(mid) == v0) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return hi;
}

class TimeSpan {
  const TimeSpan(this.start, this.end);
  final DateTime start, end; // UTC
  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

class Hora {
  const Hora(this.lord, this.span);
  final Graha lord;
  final TimeSpan span;

  /// Guru, Shukra, Budha and Chandra horas are taken as subha.
  bool get subha => const {Graha.guru, Graha.shukra, Graha.budha, Graha.chandra}.contains(lord);
}

/// Weekday lords, index = DateTime.weekday (1 Monday .. 7 Sunday).
const List<Graha> weekdayLord = [
  Graha.ravi, // unused
  Graha.chandra, Graha.kuja, Graha.budha, Graha.guru, Graha.shukra, Graha.shani, Graha.ravi,
];

/// Hora order (Chaldean): each hour the lord moves one step.
const List<Graha> _horaOrder = [
  Graha.ravi, Graha.shukra, Graha.budha, Graha.chandra, Graha.shani, Graha.guru, Graha.kuja,
];

/// Rahu kalaya: which eighth of the daytime, by weekday (1 Monday .. 7 Sunday).
const List<int> _rahuPart = [0, 2, 7, 5, 6, 4, 3, 8];

class Panchanga {
  const Panchanga({
    required this.date,
    required this.place,
    required this.sunrise,
    required this.sunset,
    required this.weekday,
    required this.tithi,
    required this.tithiEnds,
    required this.nakath,
    required this.nakathEnds,
    required this.yoga,
    required this.karana,
    required this.rahuKalaya,
    required this.horas,
    required this.moonRashi,
    required this.poya,
  });

  /// Local calendar date (year, month, day only).
  final DateTime date;
  final LithaPlace place;
  final DateTime sunrise, sunset; // UTC
  final int weekday;

  /// Values at sunrise, and when they end (UTC, null if not within 36 h).
  final int tithi, nakath, yoga, karana, moonRashi;
  final DateTime? tithiEnds, nakathEnds;
  final TimeSpan rahuKalaya;

  /// Day horas, sunrise to sunset (12 of them).
  final List<Hora> horas;

  /// Poya name if this day is a poya day.
  final String? poya;

  bool get amavaka => tithi == 29;

  /// Good times of the day in plain form: the subha horas joined where they
  /// touch, with Rahu kalaya cut out.
  List<TimeSpan> get goodTimes {
    final out = <TimeSpan>[];
    void add(DateTime s, DateTime e) {
      if (e.difference(s).inMinutes < 5) return; // a sliver left by Rahu kalaya
      if (out.isNotEmpty && !out.last.end.isBefore(s)) {
        out[out.length - 1] = TimeSpan(out.last.start, e.isAfter(out.last.end) ? e : out.last.end);
      } else {
        out.add(TimeSpan(s, e));
      }
    }

    final r = rahuKalaya;
    for (final h in horas.where((h) => h.subha)) {
      final s = h.span.start, e = h.span.end;
      if (!e.isAfter(r.start) || !s.isBefore(r.end)) {
        add(s, e);
      } else {
        if (s.isBefore(r.start)) add(s, r.start);
        if (e.isAfter(r.end)) add(r.end, e);
      }
    }
    return out;
  }
}

/// Local wall-clock time of [utc] at [place].
DateTime localTime(LithaPlace place, DateTime utc) {
  initTimeZones();
  final t = tz.TZDateTime.from(utc, tz.getLocation(place.timeZone));
  return DateTime(t.year, t.month, t.day, t.hour, t.minute);
}

String hm(LithaPlace place, DateTime utc) {
  final t = localTime(place, utc);
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

DateTime _localToUtc(LithaPlace place, int y, int m, int d, int h) {
  initTimeZones();
  return tz.TZDateTime(tz.getLocation(place.timeZone), y, m, d, h).toUtc();
}

/// Poya names by the sidereal rashi of Ravi on the poya day
/// (index = rashi): Dhanu -> Duruthu ... Vrushchika -> Unduvap.
const List<String> _poyaByRavi = [
  'වෙසක්', 'පොසොන්', 'ඇසළ', 'නිකිණි', 'බිනර', 'වප්',
  'ඉල්', 'උඳුවප්', 'දුරුතු', 'නවම්', 'මැදින්', 'බක්',
];

String poyaName(int raviRashi) => '${_poyaByRavi[raviRashi]} පොහොය';

/// Is the purnima tithi (14) running at sunset of this date? (That is the
/// rule that matches the 2025 Sri Lankan poya calendar.)
bool _isPoya(LithaPlace place, int y, int m, int d, PositionsAt pos) {
  final set = sunsetUtc(y, m, d, place.lat, place.lon) ?? _localToUtc(place, y, m, d, 18);
  return tithiAt(pos(set)) == 14;
}

int _raviRashiAtNoon(LithaPlace place, int y, int m, int d, PositionsAt pos) =>
    rashiOf(pos(_localToUtc(place, y, m, d, 12))[Graha.ravi]!);

Panchanga panchanga(DateTime localDate, PositionsAt pos, {LithaPlace place = const LithaPlace()}) {
  final y = localDate.year, m = localDate.month, d = localDate.day;
  final rise = sunriseUtc(y, m, d, place.lat, place.lon) ?? _localToUtc(place, y, m, d, 6);
  final set = sunsetUtc(y, m, d, place.lat, place.lon) ?? _localToUtc(place, y, m, d, 18);
  final p = pos(rise);
  final weekday = DateTime(y, m, d).weekday;

  final dayLen = set.difference(rise);
  final eighth = Duration(seconds: dayLen.inSeconds ~/ 8);
  final rahuStart = rise.add(eighth * (_rahuPart[weekday] - 1));

  final hourLen = Duration(seconds: dayLen.inSeconds ~/ 12);
  final first = _horaOrder.indexOf(weekdayLord[weekday]);
  final horas = [
    for (var i = 0; i < 12; i++)
      Hora(_horaOrder[(first + i) % 7], TimeSpan(rise.add(hourLen * i), rise.add(hourLen * (i + 1)))),
  ];

  String? poya;
  if (_isPoya(place, y, m, d, pos)) {
    poya = poyaName(_raviRashiAtNoon(place, y, m, d, pos));
  }

  return Panchanga(
    date: DateTime(y, m, d),
    place: place,
    sunrise: rise,
    sunset: set,
    weekday: weekday,
    tithi: tithiAt(p),
    tithiEnds: nextChange(rise, (t) => tithiAt(pos(t))),
    nakath: nakathOf(p[Graha.chandra]!),
    nakathEnds: nextChange(rise, (t) => nakathOf(pos(t)[Graha.chandra]!)),
    yoga: yogaAt(p),
    karana: karanaAt(p),
    rahuKalaya: TimeSpan(rahuStart, rahuStart.add(eighth)),
    horas: horas,
    moonRashi: rashiOf(p[Graha.chandra]!),
    poya: poya,
  );
}

/// Poya days from [from] for [days] days (local dates).
List<(DateTime, String)> poyaDays(DateTime from, int days, PositionsAt pos,
    {LithaPlace place = const LithaPlace()}) {
  final out = <(DateTime, String)>[];
  for (var i = 0; i < days; i++) {
    final day = DateTime(from.year, from.month, from.day + i);
    if (_isPoya(place, day.year, day.month, day.day, pos)) {
      // Purnima can cover two noons in rare cases: keep the first.
      if (out.isNotEmpty && day.difference(out.last.$1).inDays < 2) continue;
      var name = poyaName(_raviRashiAtNoon(place, day.year, day.month, day.day, pos));
      // Two full moons with Ravi in the same rashi: the first is the adhi (extra) month.
      if (out.isNotEmpty && out.last.$2.endsWith(name)) {
        out[out.length - 1] = (out.last.$1, 'අධි ${out.last.$2}');
      }
      out.add((day, name));
    }
  }
  return out;
}
