import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/birth_details.dart';
import 'package:hadahana/engine/horoscope.dart';

import 'helpers.dart';

BirthInput input(int y, int m, int d, int h, int min) => BirthInput(
    name: 't', year: y, month: m, day: d, hour: h, minute: min,
    lat: 6.93, lon: 79.85, placeName: 'Colombo');

void main() {
  test('sunrise in Colombo is about 05:53 on 1990-05-15 and 06:23 on 2024-01-01', () {
    // About 05:53 (May) and 06:23 (January), Sri Lanka time.
    final may = sunriseUtc(1990, 5, 15, 6.93, 79.85)!;
    final mayLocal = may.add(const Duration(hours: 5, minutes: 30));
    expect(mayLocal.hour * 60 + mayLocal.minute, closeTo(5 * 60 + 53, 3));
    final jan = sunriseUtc(2024, 1, 1, 6.93, 79.85)!;
    final janLocal = jan.add(const Duration(hours: 5, minutes: 30));
    expect(janLocal.hour * 60 + janLocal.minute, closeTo(6 * 60 + 23, 3));
  });

  test('ishta kalaya: 10:30 birth is about 4h37m = 11 ghati 32 vinadi', () {
    final k = ishtaKalaya(input(1990, 5, 15, 10, 30))!;
    expect(k.sinceSunrise.inMinutes, closeTo(277, 3));
    expect(k.ghati, 11);
  });

  test('birth before sunrise counts from the previous day sunrise', () {
    final k = ishtaKalaya(input(1990, 5, 15, 4, 0))!;
    expect(k.sinceSunrise.inHours, 22);
    expect(k.ghati, greaterThan(50));
    // 1990-05-15 was a Tuesday; before sunrise it is still Monday.
    expect(sinhalaWeekday(input(1990, 5, 15, 4, 0)), DateTime.monday);
    expect(sinhalaWeekday(input(1990, 5, 15, 10, 0)), DateTime.tuesday);
  });

  test('time unknown: no ishta kalaya', () {
    final i = BirthInput(
        name: 't', year: 1990, month: 5, day: 15, hour: 12, minute: 0,
        lat: 6.93, lon: 79.85, placeName: 'Colombo', timeKnown: false);
    expect(ishtaKalaya(i), isNull);
  });

  test('dasha shesha adds up to the first dasha end', () {
    final h = chart(3);
    final s = dashaShesha(h);
    expect(s.graha, h.dasha.first.graha);
    final years = s.years + s.months / 12 + s.days / 365.25;
    final real = h.dasha.first.end.difference(h.birthUtc).inSeconds / 86400 / 365.25;
    expect(years, closeTo(real, 0.01));
  });

  test('lagna sandhi only near the edge of a rashi', () {
    // helpers.chart puts the lagna 10° into the rashi: no sandhi.
    expect(lagnaSandhi(chart(3)), isNull);
    expect(lagnaSandhi(chart(null)), isNull);
  });

  test('shaka warsha: 1990 May is 1912', () {
    expect(shakaWarsha(chart(3)), 1912);
  });
}
