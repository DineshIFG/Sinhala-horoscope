import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/palapala/horizon.dart';

void main() {
  test('forecasts reach 10 years from today, not further', () {
    final now = DateTime.utc(2026, 12, 11);
    expect(forecastEnd(now), DateTime.utc(2036, 12, 11));
    expect(inForecast(DateTime.utc(2036, 12, 10), now), isTrue);
    expect(inForecast(DateTime.utc(2036, 12, 12), now), isFalse);
    expect(inForecast(DateTime.utc(1990, 1, 1), now), isTrue); // past periods stay
  });
}
