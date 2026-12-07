import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/profile.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';
import 'package:hadahana/engine/porondam.dart';

/// Synthetic chart with Chandra in the middle of [nakath]; other grahas
/// at fixed spots so papa can be checked.
Horoscope chart(int nakath,
    {int day = 15, int hour = 10, Map<Graha, double> longs = const {}, int? lagna = 0}) {
  final moon = nakath * nakathSpan + nakathSpan / 2;
  final l = <Graha, double>{
    for (final g in Graha.values) g: longs[g] ?? (g.index * 41.0 + 5) % 360,
    Graha.chandra: moon,
  };
  final first = lagna ?? rashiOf(moon);
  final birth = DateTime.utc(1990, 5, day, 5);
  return Horoscope(
    input: BirthInput(
        name: 't', year: 1990, month: 5, day: day, hour: hour, minute: 0,
        lat: 6.93, lon: 79.85, placeName: 'Colombo', timeKnown: lagna != null),
    birthUtc: birth,
    julianDay: 0,
    ayanamsa: 0,
    lagnaLongitude: lagna == null ? null : lagna * 30.0 + 10,
    grahas: [
      for (final g in Graha.values)
        GrahaPosition(graha: g, longitude: l[g]!, speed: 1,
            bhava: (rashiOf(l[g]!) - first + 12) % 12 + 1),
    ],
    dasha: vimshottari(moon, birth),
  );
}

PorondamItem item(PorondamResult r, String key) => r.items.firstWhere((i) => i.key == key);

void main() {
  test('every pair of nakath gives 20 results without error', () {
    for (var b = 0; b < 27; b++) {
      for (var g = 0; g < 27; g++) {
        final r = matchPorondam(bride: chart(b), groom: chart(g));
        expect(r.items.length, 20);
        expect(r.score, inInclusiveRange(0, 20));
        expect(r.major.length, 10);
        expect(r.majorOk, inInclusiveRange(0, 10));
      }
    }
  });

  test('rajju: same rajju fails (Aswida + Aslisa are both pada)', () {
    final r = matchPorondam(bride: chart(0), groom: chart(8));
    expect(item(r, 'rajju').status, PorondamStatus.bad);
    expect(r.criticalFails.map((i) => i.key), contains('rajju'));
  });

  test('vedha: Aswida and Deta pierce each other', () {
    final r = matchPorondam(bride: chart(0), groom: chart(17));
    expect(item(r, 'vedha').status, PorondamStatus.bad);
    final ok = matchPorondam(bride: chart(0), groom: chart(1));
    expect(item(ok, 'vedha').status, PorondamStatus.good);
  });

  test('mahendra: count 4 is good, count 2 is not', () {
    // Bride Aswida (0) -> groom Rehena (3): count 4.
    expect(item(matchPorondam(bride: chart(0), groom: chart(3)), 'mahendra').status,
        PorondamStatus.good);
    expect(item(matchPorondam(bride: chart(0), groom: chart(1)), 'mahendra').status,
        PorondamStatus.bad);
  });

  test('stree deergha: groom 14+ nakath after bride is good', () {
    expect(item(matchPorondam(bride: chart(0), groom: chart(14)), 'stree_deergha').status,
        PorondamStatus.good);
    expect(item(matchPorondam(bride: chart(0), groom: chart(2)), 'stree_deergha').status,
        PorondamStatus.bad);
  });

  test('yoni: serpent and mongoose are enemies', () {
    // Rehena (3) sarpa, Uthrasala (20) nakula.
    expect(item(matchPorondam(bride: chart(3), groom: chart(20)), 'yoni').status,
        PorondamStatus.bad);
    // Rehena and Muwasirasa are both sarpa.
    expect(item(matchPorondam(bride: chart(3), groom: chart(4)), 'yoni').status,
        PorondamStatus.good);
  });

  test('gana: deva with rakshasa fails, same gana is good', () {
    expect(item(matchPorondam(bride: chart(0), groom: chart(2)), 'gana').status, PorondamStatus.bad);
    expect(item(matchPorondam(bride: chart(0), groom: chart(4)), 'gana').status, PorondamStatus.good);
  });

  test('nadi: same nadi fails', () {
    // Aswida (0) and Ada (5) are both adi nadi.
    expect(item(matchPorondam(bride: chart(0), groom: chart(5)), 'nadi').status, PorondamStatus.bad);
  });

  test('papa counted from lagna, chandra and shukra; groom higher is fine', () {
    final clean = {Graha.kuja: 95.0, Graha.shani: 95.0, Graha.ravi: 95.0, Graha.rahu: 95.0, Graha.ketu: 275.0};
    final b = chart(0, longs: {...clean, Graha.shukra: 5.0}, lagna: 0);
    final p = papaPoints(b);
    // Kuja/Shani/Ravi/Rahu in Kataka = 4th from Mesha (lagna, chandra, shukra
    // all in Mesha); Ketu in Makara = 10th, not counted.
    expect(p.fromLagna, 4);
    expect(p.fromChandra, 4);
    expect(p.fromShukra, 4);
    final noTime = papaPoints(chart(0, longs: clean, lagna: null));
    expect(noTime.fromLagna, isNull);
  });

  test('birth before 6 AM counts as the previous weekday', () {
    const i = BirthInput(name: 't', year: 2026, month: 12, day: 4, hour: 4, minute: 0,
        lat: 7, lon: 80, placeName: 'x');
    expect(birthWeekday(i), DateTime.thursday);
    const j = BirthInput(name: 't', year: 2026, month: 12, day: 4, hour: 9, minute: 0,
        lat: 7, lon: 80, placeName: 'x');
    expect(birthWeekday(j), DateTime.friday);
  });

  test('profile backup JSON round trip', () {
    final p = Profile(
      id: 'a1', name: 'නිමල්', gender: Gender.male, year: 1990, month: 5, day: 15,
      hour: 10, minute: 30, placeName: 'Colombo', lat: 6.93, lon: 79.85,
      createdAt: DateTime(2026, 12, 4),
    );
    final q = Profile(
      id: 'b2', name: 'Kamala', gender: Gender.female, year: 1992, month: 1, day: 2,
      placeName: 'Dubai (AE)', lat: 25.2, lon: 55.3, timeZone: 'Asia/Dubai',
      createdAt: DateTime(2026, 12, 4),
    );
    final back = decodeProfiles(encodeProfiles([p, q]));
    expect(back.length, 2);
    expect(back[0].name, 'නිමල්');
    expect(back[0].timeText, '10:30');
    expect(back[1].timeKnown, isFalse);
    expect(back[1].gender, Gender.female);
    expect(back[1].toBirthInput().timeZone, 'Asia/Dubai');
    expect(back[1].toBirthInput().female, isTrue);
    expect(back[0].toBirthInput().female, isFalse);
  });

  test('vruksha: kiri gaha bride agrees, two hard trees do not', () {
    // Pusha (7) kiri, Aswida (0) and Berana (1) hard.
    expect(item(matchPorondam(bride: chart(7), groom: chart(0)), 'vruksha').status,
        PorondamStatus.good);
    expect(item(matchPorondam(bride: chart(0), groom: chart(7)), 'vruksha').status,
        PorondamStatus.average);
    expect(item(matchPorondam(bride: chart(0), groom: chart(1)), 'vruksha').status,
        PorondamStatus.bad);
  });

  test('pakshi: owl is the enemy of other birds, same bird is good', () {
    // Ada (5) owl, Aswida (0) eagle, Berana (1) eagle.
    expect(item(matchPorondam(bride: chart(5), groom: chart(0)), 'pakshi').status,
        PorondamStatus.bad);
    expect(item(matchPorondam(bride: chart(0), groom: chart(1)), 'pakshi').status,
        PorondamStatus.good);
  });

  test('bhootha: apo and thejo are opposed', () {
    // Ada (5) apo, Hatha (12) thejo.
    expect(item(matchPorondam(bride: chart(5), groom: chart(12)), 'bhootha').status,
        PorondamStatus.bad);
  });

  test('linga: female bride and male groom agree, two male do not', () {
    // Kethi (2) female, Aswida (0) male.
    expect(item(matchPorondam(bride: chart(2), groom: chart(0)), 'linga').status,
        PorondamStatus.good);
    expect(item(matchPorondam(bride: chart(0), groom: chart(1)), 'linga').status,
        PorondamStatus.bad);
  });

  test('ayush: distance 3 to 5 does not agree, 1 to 2 does', () {
    expect(item(matchPorondam(bride: chart(0), groom: chart(3)), 'ayush').status,
        PorondamStatus.bad);
    expect(item(matchPorondam(bride: chart(0), groom: chart(1)), 'ayush').status,
        PorondamStatus.good);
    // Across Abhijith: Uthrasala (20) to Suwana (21) is 3 on the 28 wheel.
    expect(item(matchPorondam(bride: chart(20), groom: chart(21)), 'ayush').status,
        PorondamStatus.bad);
  });
}
