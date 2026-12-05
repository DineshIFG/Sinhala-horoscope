/// Puts it all together: birth details in, full kendaraya data out.
library;

import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'constants.dart';
import 'dasha.dart';
import 'ephemeris.dart';

bool _tzReady = false;

void initTimeZones() {
  if (_tzReady) return;
  tzdata.initializeTimeZones();
  _tzReady = true;
}

class BirthInput {
  const BirthInput({
    required this.name,
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.lat,
    required this.lon,
    required this.placeName,
    this.timeZone = 'Asia/Colombo',
    this.timeKnown = true,
    this.female,
  });

  final String name;
  final int year, month, day, hour, minute;
  final double lat, lon;
  final String placeName;

  /// IANA zone, e.g. Asia/Colombo. Handles the 1996-2006 +6:30/+6:00 change.
  final String timeZone;

  /// If false, lagna and bhava are not shown (Chandra kendaraya only).
  final bool timeKnown;

  /// True for a woman, false for a man, null if not given. Used by the
  /// marriage palapala (spouse wording, 8th house, Guru as pati karaka).
  final bool? female;

  /// Birth moment in UTC using the historical rules of [timeZone].
  DateTime toUtc() {
    initTimeZones();
    final loc = tz.getLocation(timeZone);
    return tz.TZDateTime(loc, year, month, day, hour, minute).toUtc();
  }
}

class GrahaPosition {
  GrahaPosition({
    required this.graha,
    required this.longitude,
    required this.speed,
    required this.bhava,
  });

  final Graha graha;
  final double longitude;
  final double speed;

  /// 1..12 counted from lagna (whole sign). From Chandra if time unknown.
  final int bhava;

  int get rashi => rashiOf(longitude);
  int get nakath => nakathOf(longitude);
  int get pada => padaOf(longitude);

  /// Vakri. Rahu/Ketu are always retrograde, so not flagged.
  bool get vakri =>
      speed < 0 && graha != Graha.rahu && graha != Graha.ketu;

  bool get uchcha => uchchaRashi[graha] == rashi;
  bool get neecha =>
      uchchaRashi.containsKey(graha) && (uchchaRashi[graha]! + 6) % 12 == rashi;
  bool get swakshethra => swaRashi[graha]?.contains(rashi) ?? false;
}

class Horoscope {
  Horoscope({
    required this.input,
    required this.birthUtc,
    required this.julianDay,
    required this.ayanamsa,
    required this.lagnaLongitude,
    required this.grahas,
    required this.dasha,
  });

  final BirthInput input;
  final DateTime birthUtc;
  final double julianDay;
  final double ayanamsa;

  /// Null when birth time is unknown.
  final double? lagnaLongitude;
  final List<GrahaPosition> grahas;
  final List<DashaPeriod> dasha;

  int? get lagnaRashi =>
      lagnaLongitude == null ? null : rashiOf(lagnaLongitude!);

  /// Rashi used as house 1: lagna, or Chandra rashi if time unknown.
  int get firstHouseRashi => lagnaRashi ?? of(Graha.chandra).rashi;

  GrahaPosition of(Graha g) => grahas.firstWhere((p) => p.graha == g);

  int get janmaNakath => of(Graha.chandra).nakath;
  int get janmaPada => of(Graha.chandra).pada;

  /// Graha in a given rashi (for drawing the kendaraya).
  List<GrahaPosition> inRashi(int r) =>
      grahas.where((p) => p.rashi == r).toList();

  DashaPeriod? mahaAt(DateTime t) {
    for (final d in dasha) {
      if (d.contains(t)) return d;
    }
    return null;
  }

  DashaPeriod? antaraAt(DateTime t) {
    final m = mahaAt(t);
    if (m == null) return null;
    for (final a in m.antara) {
      if (a.contains(t)) return a;
    }
    return null;
  }
}

/// Main entry point.
Horoscope calculateHoroscope(BirthInput input, Ephemeris eph) {
  final utc = input.toUtc();
  final jd = eph.julianDayUt(utc);
  final lagnaLon = input.timeKnown ? eph.lagna(jd, input.lat, input.lon) : null;

  final raw = {for (final g in Graha.values) g: eph.graha(jd, g)};
  final firstRashi =
      lagnaLon != null ? rashiOf(lagnaLon) : rashiOf(raw[Graha.chandra]!.longitude);

  final grahas = [
    for (final g in Graha.values)
      GrahaPosition(
        graha: g,
        longitude: raw[g]!.longitude,
        speed: raw[g]!.speed,
        bhava: (rashiOf(raw[g]!.longitude) - firstRashi + 12) % 12 + 1,
      ),
  ];

  return Horoscope(
    input: input,
    birthUtc: utc,
    julianDay: jd,
    ayanamsa: eph.ayanamsa(jd),
    lagnaLongitude: lagnaLon,
    grahas: grahas,
    dasha: vimshottari(raw[Graha.chandra]!.longitude, utc),
  );
}

/// Current sidereal positions (gochara / transits) for "now".
Map<Graha, double> currentPositions(Ephemeris eph, DateTime nowUtc) {
  final jd = eph.julianDayUt(nowUtc);
  return {for (final g in Graha.values) g: eph.graha(jd, g).longitude};
}
