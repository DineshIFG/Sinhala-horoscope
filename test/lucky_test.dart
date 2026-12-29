import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/palapala/daily.dart';
import 'package:hadahana/palapala/lucky.dart';

/// Grahas moving at about their real average speed.
Map<Graha, double> _sky(DateTime t) {
  final d = t.difference(DateTime.utc(2027)).inMinutes / 1440;
  return {
    Graha.ravi: norm360(256 + 0.9856 * d),
    Graha.chandra: norm360(170 + 13.176 * d),
    Graha.kuja: norm360(130 + 0.524 * d),
    Graha.budha: norm360(250 + 1.2 * d),
    Graha.guru: norm360(120 + 0.083 * d),
    Graha.shukra: norm360(210 + 1.1 * d),
    Graha.shani: norm360(343 + 0.033 * d),
    Graha.rahu: norm360(297 - 0.053 * d),
    Graha.ketu: norm360(117 - 0.053 * d),
  };
}

void main() {
  final days = [for (var i = 0; i < 365; i++) LuckyDay(DateTime(2027, 1, 1 + i), _sky)];

  test('no lagna gets the same colour or number two days in a row', () {
    for (var l = 0; l < 12; l++) {
      for (var i = 1; i < days.length; i++) {
        expect(days[i].colourGraha(l), isNot(days[i - 1].colourGraha(l)), reason: 'lagna $l day $i');
        expect(days[i].numberGraha(l), isNot(days[i - 1].numberGraha(l)), reason: 'lagna $l day $i');
      }
    }
  });

  test('the 12 lagna get about four different colours a day', () {
    var kinds = 0;
    for (final d in days) {
      kinds += {for (var l = 0; l < 12; l++) d.colourGraha(l)}.length;
    }
    expect(kinds / days.length, greaterThan(3));
  });

  test('a reading shows the colour and number of its lagna', () {
    final day = DateTime(2027, 1, 5);
    final all = dailyAll(5, day: day, lucky: LuckyDay(day, _sky));
    expect({for (final r in all) r.colour}.length, greaterThan(1));
    expect(all.every((r) => r.number >= 1 && r.number <= 9), isTrue);
  });
}
