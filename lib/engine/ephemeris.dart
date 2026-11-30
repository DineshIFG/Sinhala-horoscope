/// Thin wrapper over Swiss Ephemeris (sweph package).
///
/// Uses the built-in Moshier ephemeris (no data files needed, works the same
/// on Android, iOS and web; accuracy is well under 1 arc-second for planets,
/// far more than astrology needs) with Lahiri (Chitrapaksha) ayanamsa.
library;

import 'package:sweph/sweph.dart';

import 'constants.dart';

class GrahaRaw {
  const GrahaRaw(this.longitude, this.speed);

  /// Sidereal (nirayana) longitude, 0..360.
  final double longitude;

  /// Degrees per day; negative = vakri (retrograde).
  final double speed;
}

abstract class Ephemeris {
  double julianDayUt(DateTime utc);
  double ayanamsa(double jdUt);
  GrahaRaw graha(double jdUt, Graha g);
  double lagna(double jdUt, double lat, double lon);
}

class SwephEphemeris implements Ephemeris {
  SwephEphemeris({this.trueNode = false});

  /// Rahu from the true node instead of the mean node.
  final bool trueNode;

  static bool _ready = false;

  /// Call once before use. [modulePath] only for plain Dart tests.
  static Future<void> init({String? modulePath}) async {
    if (_ready) return;
    await Sweph.init(modulePath: modulePath);
    Sweph.swe_set_sid_mode(SiderealMode.SE_SIDM_LAHIRI);
    _ready = true;
  }

  static final SwephFlag _flags = SwephFlag.SEFLG_MOSEPH |
      SwephFlag.SEFLG_SIDEREAL |
      SwephFlag.SEFLG_SPEED;

  static const Map<Graha, HeavenlyBody> _bodies = {
    Graha.ravi: HeavenlyBody.SE_SUN,
    Graha.chandra: HeavenlyBody.SE_MOON,
    Graha.kuja: HeavenlyBody.SE_MARS,
    Graha.budha: HeavenlyBody.SE_MERCURY,
    Graha.guru: HeavenlyBody.SE_JUPITER,
    Graha.shukra: HeavenlyBody.SE_VENUS,
    Graha.shani: HeavenlyBody.SE_SATURN,
  };

  @override
  double julianDayUt(DateTime utc) {
    final u = utc.toUtc();
    final hour = u.hour + u.minute / 60 + u.second / 3600;
    return Sweph.swe_julday(
        u.year, u.month, u.day, hour, CalendarType.SE_GREG_CAL);
  }

  @override
  double ayanamsa(double jdUt) => Sweph.swe_get_ayanamsa_ex_ut(
      jdUt, SwephFlag.SEFLG_MOSEPH | SwephFlag.SEFLG_SIDEREAL);

  @override
  GrahaRaw graha(double jdUt, Graha g) {
    if (g == Graha.rahu || g == Graha.ketu) {
      final node = Sweph.swe_calc_ut(
        jdUt,
        trueNode ? HeavenlyBody.SE_TRUE_NODE : HeavenlyBody.SE_MEAN_NODE,
        _flags,
      );
      final lon = g == Graha.rahu ? node.longitude : node.longitude + 180;
      return GrahaRaw(norm360(lon), node.speedInLongitude);
    }
    final c = Sweph.swe_calc_ut(jdUt, _bodies[g]!, _flags);
    return GrahaRaw(norm360(c.longitude), c.speedInLongitude);
  }

  @override
  double lagna(double jdUt, double lat, double lon) {
    final h = Sweph.swe_houses_ex(
        jdUt, SwephFlag.SEFLG_SIDEREAL, lat, lon, Hsys.W);
    return norm360(h.ascmc[0]);
  }
}
