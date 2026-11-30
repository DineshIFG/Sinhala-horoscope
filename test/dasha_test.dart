import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';

void main() {
  test('nakatha and pada', () {
    // 20° Mesha = Berana pada 2 (example in the research doc).
    expect(nakathOf(20), 1);
    expect(nakathSi[nakathOf(20)], 'බෙරණ');
    expect(padaOf(20), 2);
    expect(nakathOf(359.99), 26);
    expect(rashiOf(359.99), 11);
    expect(nakathLord(1), Graha.shukra);
    expect(nakathLord(26), Graha.budha);
  });

  test('dasha balance: Chandra 20° Mesha gives Shukra 10 years', () {
    expect(dashaBalanceYears(20), closeTo(10, 1e-9));
  });

  test('vimshottari list adds up to 120 years and antara fill the maha', () {
    final birth = DateTime.utc(1990, 5, 15, 5);
    final d = vimshottari(20, birth);
    expect(d.first.graha, Graha.shukra);
    expect(d.map((e) => e.graha).toList().sublist(0, 3),
        [Graha.shukra, Graha.ravi, Graha.chandra]);
    final years =
        d.last.end.difference(d.first.start).inMicroseconds / 864e8 / 365.25;
    expect(years, closeTo(120, 1e-6));
    // Shukra balance at birth = 10 years.
    final bal = d.first.end.difference(birth).inMicroseconds / 864e8 / 365.25;
    expect(bal, closeTo(10, 1e-6));
    for (final m in d) {
      expect(m.antara.first.graha, m.graha);
      expect(m.antara.first.start, m.start);
      expect(m.antara.last.end.difference(m.end).inSeconds.abs(), lessThan(2));
    }
    // Shukra-Shani antara = 20*19/120 = 3.1667 years.
    final ss = d.first.antara.firstWhere((a) => a.graha == Graha.shani);
    expect(ss.end.difference(ss.start).inMicroseconds / 864e8 / 365.25,
        closeTo(3.16667, 1e-4));
  });

  test('Sri Lanka time zone history', () {
    BirthInput at(int y, int m, int d, int h) => BirthInput(
        name: '', year: y, month: m, day: d, hour: h, minute: 0,
        lat: 0, lon: 0, placeName: '');
    expect(at(1990, 5, 15, 10).toUtc(), DateTime.utc(1990, 5, 15, 4, 30));
    // 1996-10 to 2006-04 Sri Lanka was UTC+6:00.
    expect(at(2000, 1, 1, 6).toUtc(), DateTime.utc(2000, 1, 1, 0, 0));
    expect(at(2010, 1, 1, 6).toUtc(), DateTime.utc(2010, 1, 1, 0, 30));
  });
}
