// Needs the native Swiss Ephemeris library. Run with:
//   SWEPH_DYLIB_PATH=/path/to/libsweph.so flutter test test/engine_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/ephemeris.dart';
import 'package:hadahana/engine/horoscope.dart';

void main() {
  final lib = Platform.environment['SWEPH_DYLIB_PATH'];
  final skip = lib == null ? 'SWEPH_DYLIB_PATH not set' : null;

  setUpAll(() async {
    if (lib != null) await SwephEphemeris.init(modulePath: lib);
  });

  // Reference values from independent Meeus formulas (sun ~0.01°,
  // moon ~0.3°, ascendant exact from sidereal time) + Lahiri approximation.
  test('Colombo 1990-05-15 10:30 (UTC+5:30)', () {
    final h = calculateHoroscope(
      const BirthInput(name: 't', year: 1990, month: 5, day: 15, hour: 10,
          minute: 30, lat: 6.9271, lon: 79.8612, placeName: 'Colombo'),
      SwephEphemeris(),
    );
    expect(h.birthUtc, DateTime.utc(1990, 5, 15, 5, 0));
    expect(h.ayanamsa, closeTo(23.718, 0.02));
    expect(h.of(Graha.ravi).longitude, closeTo(30.401, 0.05));
    expect(h.of(Graha.chandra).longitude, closeTo(269.826, 0.5));
    expect(h.lagnaLongitude!, closeTo(94.324, 0.1));
    expect(h.lagnaRashi, 3); // Kataka
    expect(h.of(Graha.ketu).longitude,
        closeTo(norm360(h.of(Graha.rahu).longitude + 180), 1e-9));
    expect(h.of(Graha.ravi).bhava, 11); // Vrushabha from Kataka
  }, skip: skip);

  test('Kandy 2000-01-01 06:00 (UTC+6:00 era)', () {
    final h = calculateHoroscope(
      const BirthInput(name: 't', year: 2000, month: 1, day: 1, hour: 6,
          minute: 0, lat: 7.2906, lon: 80.6337, placeName: 'Kandy'),
      SwephEphemeris(),
    );
    expect(h.birthUtc, DateTime.utc(2000, 1, 1));
    expect(h.of(Graha.ravi).longitude, closeTo(256.01, 0.05));
    expect(h.of(Graha.chandra).longitude, closeTo(193.427, 0.5));
    expect(h.lagnaLongitude!, closeTo(243.784, 0.1));
    expect(h.lagnaRashi, 8); // Dhanu
  }, skip: skip);
}
