import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:hadahana/palapala/daily.dart';
import 'package:hadahana/palapala/daily_texts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('wordings: 12 houses x 3 more, 4 areas x 3 levels x 3', () {
    expect(moonHouseMore.length, 12);
    expect(moonHouseMore.every((h) => h.length == 3), isTrue);
    expect(areaStars.length, 12);
    expect(areaStars.every((h) => h.length == DayArea.values.length), isTrue);
    expect(areaLines.length, DayArea.values.length);
    expect(areaLines.every((a) => a.length == 3 && a.every((l) => l.length == 3)), isTrue);
  });

  test('text and number change from one day to the next in the same rashi', () {
    for (var d = 1; d < 28; d++) {
      final a = dailyForLagna(0, 5, day: DateTime(2027, 1, d));
      final b = dailyForLagna(0, 5, day: DateTime(2027, 1, d + 1));
      expect(a.text, isNot(b.text));
      expect(a.number, isNot(b.number));
      expect(a.stars, b.stars);
      expect(a.number, inInclusiveRange(1, 9));
      expect(a.areas.length, 4);
      expect(a.areas.every((x) => x.stars >= 1 && x.stars <= 5 && x.text.isNotEmpty), isTrue);
    }
  });

  test('one missed day keeps the streak, but only once a week', () async {
    SharedPreferences.setMockInitialValues({});
    final w = CoinWallet.instance;
    Future<int> open(int day) async {
      w.resetForTest();
      await w.load(now: DateTime(2027, 1, day, 9));
      return w.streak;
    }

    expect(await open(1), 1);
    expect(await open(2), 2);
    expect(await open(4), 3); // missed the 3rd
    expect(await open(6), 1); // missed again too soon
    expect(w.daysUsed, 4);
  });
}
