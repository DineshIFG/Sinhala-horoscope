// Needs the native Swiss Ephemeris library. Run with:
//   SWEPH_DYLIB_PATH=/path/to/libsweph.so flutter test test/panchanga_sweph_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/ephemeris.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/engine/muhurta.dart';
import 'package:hadahana/engine/panchanga.dart';

void main() {
  final lib = Platform.environment['SWEPH_DYLIB_PATH'];
  final skip = lib == null ? 'SWEPH_DYLIB_PATH not set' : null;

  setUpAll(() async {
    if (lib != null) await SwephEphemeris.init(modulePath: lib);
  });

  Map<Graha, double> pos(DateTime t) => currentPositions(SwephEphemeris(), t);

  test('2025 poya days match the Sri Lankan calendar', () {
    final p = poyaDays(DateTime(2025, 1, 1), 365, pos);
    for (final x in p) {
      // ignore: avoid_print
      print('${x.$1.toIso8601String().substring(0, 10)} ${x.$2}');
    }
    final dates = p.map((x) => x.$1.toIso8601String().substring(0, 10)).toList();
    expect(dates, [
      '2025-01-13', '2025-02-12', '2025-03-13', '2025-04-12', '2025-05-12', '2025-06-10',
      '2025-07-10', '2025-08-08', '2025-09-07', '2025-10-06', '2025-11-05', '2025-12-04',
    ]);
    expect(p.map((x) => x.$2).first, contains('දුරුතු'));
    expect(p.map((x) => x.$2).last, contains('උඳුවප්'));
    expect(p.firstWhere((x) => x.$1 == DateTime(2025, 5, 12)).$2, contains('වෙසක්'));
  }, skip: skip);

  test('a day of panchanga in Colombo', () {
    final d = panchanga(DateTime(2025, 5, 12), pos);
    // ignore: avoid_print
    print('rise ${hm(d.place, d.sunrise)} set ${hm(d.place, d.sunset)} '
        '${tithiName(d.tithi)} until ${d.tithiEnds == null ? '-' : hm(d.place, d.tithiEnds!)} '
        'nakath ${d.nakath} yoga ${yogaSi[d.yoga]} karana ${karanaSi(d.karana)} '
        'rahu ${hm(d.place, d.rahuKalaya.start)}-${hm(d.place, d.rahuKalaya.end)} poya ${d.poya}');
    expect(d.weekday, DateTime.monday);
    expect(d.poya, contains('වෙසක්'));
  }, skip: skip);

  test('subha nakath: weddings in the next 60 days follow the rules', () {
    final r = findMuhurta(MuhurtaEvent.vivaha, DateTime(2026, 12, 8), 60, pos);
    for (final w in r.take(5)) {
      // ignore: avoid_print
      print('${w.day.toIso8601String().substring(0, 10)} ${hm(const LithaPlace(), w.span.start)} '
          '${w.score} ${w.reasons.join(', ')}');
    }
    expect(r, isNotEmpty);
    for (final w in r) {
      expect(MuhurtaEvent.vivaha.nakath, contains(w.nakath));
      expect(MuhurtaEvent.vivaha.weekdays, contains(w.day.weekday));
      expect(riktaTithi, isNot(contains(w.tithi)));
    }
  }, skip: skip);
}
