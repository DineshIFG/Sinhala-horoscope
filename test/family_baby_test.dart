import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_sheet.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:hadahana/data/profile.dart';
import 'package:hadahana/data/relation.dart';
import 'package:hadahana/engine/baby_nakath.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/muhurta.dart';
import 'package:hadahana/engine/panchanga.dart';
import 'package:hadahana/notify/reschedule.dart';
import 'package:hadahana/palapala/remedies.dart';
import 'package:hadahana/report/nakath_report.dart';
import 'package:hadahana/ui/remedy_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'today_test.dart' show fakePos;

Profile _p(String id, {Relation? rel, bool notify = true}) => Profile(
      id: id,
      name: id,
      gender: Gender.male,
      year: 1990,
      month: 1,
      day: 1,
      placeName: 'Colombo',
      lat: 6.9,
      lon: 79.8,
      createdAt: DateTime(2026),
      relation: rel,
      notify: notify,
    );

void main() {
  test('profile keeps relation and notify through JSON', () {
    final p = Profile.fromJson(_p('a', rel: Relation.mother, notify: false).toJson());
    expect(p.relation, Relation.mother);
    expect(p.notify, isFalse);
    final old = Profile.fromJson({'id': 'x', 'date': '1990-01-01', 'lat': 1, 'lon': 2});
    expect(old.relation, isNull);
    expect(old.notify, isTrue);
  });

  test('notify list: only switched on, me first, at most 6', () {
    final list = notifyProfiles([
      _p('m', rel: Relation.mother),
      _p('off', notify: false),
      _p('me', rel: Relation.self),
      for (var i = 0; i < 8; i++) _p('c$i', rel: Relation.child),
    ]);
    expect(list.first.id, 'me');
    expect(list.length, maxNotifyProfiles);
    expect(list.any((p) => p.id == 'off'), isFalse);
  });

  group('view gate', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      CoinWallet.instance.resetForTest();
    });

    test('3 free charts a day, same chart again is free, new day resets', () async {
      final w = CoinWallet.instance;
      final d = DateTime(2026, 12, 8, 9);
      expect(await w.takeFreeView('a', now: d), isTrue);
      expect(await w.takeFreeView('b', now: d), isTrue);
      expect(await w.takeFreeView('c', now: d), isTrue);
      expect(await w.takeFreeView('a', now: d), isTrue);
      expect(await w.takeFreeView('d', now: d), isFalse);
      await w.markViewed('d', now: d);
      expect(await w.takeFreeView('d', now: d), isTrue);
      expect(await w.takeFreeView('d', now: DateTime(2026, 12, 9)), isTrue);
    });

    test('spend takes coins only when there are enough', () async {
      final w = CoinWallet.instance;
      await w.load(now: DateTime(2026, 12, 8));
      final b = w.balance;
      expect(await w.spend(CoinRules.viewCost), isTrue);
      expect(w.balance, b - CoinRules.viewCost);
      expect(await w.spend(10000), isFalse);
    });
  });

  test('good times: joined, never inside Rahu kalaya', () {
    for (var d = 1; d <= 14; d++) {
      final p = panchanga(DateTime(2026, 12, d), fakePos);
      final g = p.goodTimes;
      for (var i = 0; i < g.length; i++) {
        expect(g[i].end.isAfter(g[i].start), isTrue);
        expect(g[i].end.isAfter(p.rahuKalaya.start) && g[i].start.isBefore(p.rahuKalaya.end), isFalse);
        if (i > 0) expect(g[i].start.isAfter(g[i - 1].end), isTrue);
      }
    }
  });

  test('ganda moola: junction padas only', () {
    expect(isGandaMoola(8, 4), isTrue); // Aslisa 4
    expect(isGandaMoola(9, 1), isTrue); // Maa 1
    expect(isGandaMoola(26, 4), isTrue); // Revathi 4
    expect(isGandaMoola(0, 1), isTrue); // Aswida 1
    expect(isGandaMoola(8, 3), isFalse);
    expect(isGandaMoola(3, 1), isFalse);
  });

  test('every graha and porondam has a remedy', () {
    for (final g in Graha.values) {
      expect(grahaRemedy(g).steps, isNotEmpty);
    }
    expect(porondamRemedy('rajju').title, contains('රජ්ජු'));
    expect(porondamRemedy('yoni').steps, isNotEmpty);
  });

  test('baby nakath: windows inside each age range, past ones marked', () {
    final baby = chart(3, born: DateTime.utc(2026, 11, 20, 5));
    final plan = babyNakath(baby, DateTime(2026, 12, 8), fakePos);
    expect(plan.events.length, babyWindows.length);
    final naming = plan.events.first;
    expect(naming.event, MuhurtaEvent.namaTabima);
    expect(naming.past, isFalse);
    expect(naming.from, DateTime(2026, 12, 9)); // window already open: from tomorrow
    for (final e in plan.events) {
      expect(e.windows.length, lessThanOrEqualTo(babyTopN));
      for (final w in e.windows) {
        expect(w.day.isBefore(e.from), isFalse);
        expect(w.day.isBefore(DateTime(e.from.year, e.from.month, e.from.day + e.days)), isTrue);
        expect(e.event.nakath, contains(w.nakath));
      }
    }
    final older = babyNakath(chart(3, born: DateTime.utc(2025, 1, 1)), DateTime(2026, 12, 8), fakePos);
    expect(older.events.first.past, isTrue);
  });

  testWidgets('baby nakath PDF blocks and the remedy box lay out', (tester) async {
    final plan = babyNakath(chart(3, born: DateTime.utc(2026, 11, 20, 5)), DateTime(2026, 12, 8), fakePos);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            ...babyNakathBlocks(plan),
            ...muhurtaBlocks(MuhurtaEvent.wyaparaya, plan.events.first.windows, DateTime(2026, 12, 9), 30, [plan.baby]),
            RemedyBox(remedy: grahaRemedy(Graha.shani), initiallyExpanded: true),
          ]),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('ශනි සඳහා පිළියම්'), findsOneWidget);
  });

  test('reward source default: short ads unsupported in tests', () {
    expect(const RewardSource().supported, isFalse);
  });
}
