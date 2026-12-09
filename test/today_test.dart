import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/profile.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/panchanga.dart';
import 'package:hadahana/palapala/daily.dart';
import 'package:hadahana/palapala/period.dart';
import 'package:hadahana/ui/app_scope.dart';
import 'package:hadahana/ui/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Made-up positions: Moon 13.2° a day ahead of the Sun (tithi changes daily).
Map<Graha, double> fakePos(DateTime t) {
  final days = t.difference(DateTime.utc(2026, 12, 1)).inMinutes / 1440;
  final sun = 230 + days;
  return {
    for (final g in Graha.values) g: 10.0,
    Graha.ravi: sun % 360,
    Graha.chandra: (sun + 12.2 * days) % 360,
  };
}

void main() {
  test('tithi, karana, yoga from sun and moon', () {
    expect(tithiAt({Graha.ravi: 0, Graha.chandra: 5}), 0);
    expect(tithiAt({Graha.ravi: 0, Graha.chandra: 175}), 14);
    expect(tithiAt({Graha.ravi: 100, Graha.chandra: 99}), 29);
    expect(tithiName(29), 'අව අමාවක');
    expect(karanaSi(0), 'කිංස්තුඝ්න');
    expect(karanaSi(1), 'බව');
    expect(isVishti(7), isTrue);
    expect(karanaSi(59), 'නාග');
  });

  test('rahu kalaya on a Monday is the 2nd eighth of the day', () {
    final p = panchanga(DateTime(2026, 12, 7), fakePos); // Monday
    final eighth = p.sunset.difference(p.sunrise).inSeconds / 8;
    expect(p.rahuKalaya.start.difference(p.sunrise).inSeconds, closeTo(eighth, 2));
    expect(p.horas.first.lord, Graha.chandra); // Monday starts with the Chandra hora
    expect(p.horas.length, 12);
  });

  test('nextChange finds the minute a value changes', () {
    final t0 = DateTime.utc(2026, 1, 1);
    final c = nextChange(t0, (t) => t.isBefore(DateTime.utc(2026, 1, 1, 5, 17)) ? 0 : 1)!;
    expect(c.difference(DateTime.utc(2026, 1, 1, 5, 17)).inSeconds.abs(), lessThan(61));
  });

  test('daily readings: 12 lagna, house counted from lagna; tara bala', () {
    final all = dailyAll(3);
    expect(all.length, 12);
    expect(all[3].house, 1);
    expect(all[0].house, 4);
    expect(taraOf(0, 0), 1);
    expect(taraOf(0, 1), 2);
    expect(taraOf(5, 4), 9);
    final r = dailyPersonal(chart(3), 3, chart(3).janmaNakath + 1);
    expect(r.taraText, contains('ගැළපෙනවා'));
  });

  testWidgets('today screen shows litha, personal card and 12 lagna', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ProfileStore();
    await store.load();
    await store.save(Profile(
        id: 'a', name: 'Nimal', gender: Gender.male, year: 1990, month: 5, day: 15, hour: 10, minute: 30,
        placeName: 'Colombo', lat: 6.93, lon: 79.85, createdAt: DateTime(2026)));
    await tester.pumpWidget(AppScope(
      store: store,
      child: MaterialApp(
        home: Scaffold(
          body: TodayScreen(positionsAt: fakePos, today: DateTime(2026, 12, 7), horoscopeFor: (_) => chart(3)),
        ),
      ),
    ));
    // The person's own day comes first, then the almanac.
    expect(find.byKey(const Key('personal_day')), findsOneWidget);
    expect(find.text('Nimal ගේ අද දවස'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('litha')), 200);
    expect(find.byKey(const Key('litha')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('open_avurudu')), 200);
    expect(find.byKey(const Key('open_avurudu')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('next_day')), -200);
    await tester.tap(find.byKey(const Key('next_day')));
    await tester.pump();
    expect(find.text('2026 දෙසැම්බර් 8'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('මීන ලග්නය'), 300);
    expect(find.text('මීන ලග්නය'), findsOneWidget);
  });

  test('week and month outlook: one score per day, best and careful days', () {
    final w = periodOutlook(chart(3), DateTime(2026, 12, 7), 7, fakePos);
    expect(w.days.length, 7);
    expect(w.days.first.day, DateTime(2026, 12, 7));
    expect(w.days.every((d) => d.stars >= 1 && d.stars <= 5), isTrue);
    final m = periodOutlook(chart(3), DateTime(2026, 12, 7), 30, fakePos);
    expect(m.days.last.day, DateTime(2027, 1, 5));
    expect(m.best.every((d) => d.stars >= 4), isTrue);
    expect(m.careful.every((d) => d.stars <= 2), isTrue);
    expect(m.summary, isNotEmpty);
  });

  testWidgets('week / month card switches to the 30-day calendar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ProfileStore();
    await store.load();
    await store.save(Profile(
        id: 'a', name: 'Nimal', gender: Gender.male, year: 1990, month: 5, day: 15, hour: 10, minute: 30,
        placeName: 'Colombo', lat: 6.93, lon: 79.85, createdAt: DateTime(2026)));
    await tester.pumpWidget(AppScope(
      store: store,
      child: MaterialApp(
        home: Scaffold(
          body: TodayScreen(positionsAt: fakePos, today: DateTime(2026, 12, 7), horoscopeFor: (_) => chart(3)),
        ),
      ),
    ));
    await tester.scrollUntilVisible(find.byKey(const Key('period_card')), 300);
    expect(find.byKey(const Key('period_summary')), findsOneWidget);
    final month = find.descendant(of: find.byKey(const Key('period_toggle')), matching: find.text('මාසය'));
    await tester.ensureVisible(month);
    await tester.pumpAndSettle();
    await tester.tap(month);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('period_card')), matching: find.text('31')), findsOneWidget);
  });
}
