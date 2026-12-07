import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_sheet.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/palapala/apala.dart';
import 'package:hadahana/palapala/name_letters.dart';
import 'package:hadahana/palapala/year_ahead.dart';
import 'package:hadahana/ui/extras_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

class _Ads extends RewardSource {
  @override
  bool get supported => true;
  @override
  bool get ready => true;
  @override
  void load() {}
  @override
  Future<bool> show() async => true;
}

/// Slow grahas fixed, Shani moves one rashi on 2027-03-01.
Map<Graha, double> _fake(DateTime t) => {
      for (final g in Graha.values) g: 5.0,
      Graha.shani: t.isBefore(DateTime.utc(2027, 3, 1)) ? 335.0 : 5.0, // Meena -> Mesha
      Graha.guru: 65.0, // Mithuna
      Graha.rahu: 320.0,
      Graha.kuja: 100.0,
      Graha.ravi: (t.month * 30.0) % 360,
    };

void main() {
  test('name letters: every pada has a letter; Aswida 1 is චු', () {
    for (var n = 0; n < 27; n++) {
      expect(nameLetters[n].length, 4);
    }
    expect(const NameLetters(nakath: 0, pada: 1).main, 'චු');
    expect(const NameLetters(nakath: 26, pada: 4).main, 'චි');
    expect(nameLettersSi(const NameLetters(nakath: 5, pada: 3)), contains('ඟ'));
  });

  test('year ahead: 12 months, stars 1..5, Shani maaru found on the right day', () {
    final h = chart(3); // Chandra in a fixed rashi
    final y = yearAhead(h, DateTime.utc(2026, 12, 7), _fake);
    expect(y.months.length, 12);
    expect(y.months.first.start, DateTime.utc(2026, 12));
    expect(y.months.last.start, DateTime.utc(2027, 11));
    for (final m in y.months) {
      expect(m.stars, inInclusiveRange(1, 5));
      expect(m.notes, isNotEmpty);
    }
    final shani = y.changes.where((c) => c.graha == Graha.shani).toList();
    expect(shani.length, 1);
    expect(shani.single.date, DateTime.utc(2027, 3, 1));
    expect(shani.single.toRashi, 0);
  });

  test('shani apala houses', () {
    expect(shaniApala(1), contains('සාඩේසාති'));
    expect(shaniApala(8), contains('අෂ්ටම'));
    expect(shaniApala(4), contains('අර්ධාෂ්ටක'));
    expect(shaniApala(3), isNull);
  });

  testWidgets('year tab: first month free, rest unlocked with coins', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 30});
    CoinWallet.instance.resetForTest();
    await CoinWallet.instance.load(now: DateTime(2026, 12, 7));
    rewardSource = _Ads();
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: YearAheadTab(h: chart(3), positionsAt: _fake, from: DateTime.utc(2026, 12, 7)),
      ),
    ));
    expect(find.text('2026 දෙසැම්බර්'), findsOneWidget);
    expect(find.text('2027 ජනවාරි'), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('unlock_year')), 300);
    await tester.tap(find.byKey(const Key('unlock_year')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unlock_coins')));
    await tester.pumpAndSettle();
    expect(CoinWallet.instance.balance, 30 - CoinRules.yearAheadCost);
    await tester.scrollUntilVisible(find.text('2027 ජනවාරි'), 300);
    expect(find.text('2027 ජනවාරි'), findsOneWidget);
  });

  testWidgets('name letters card unlocks', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 10});
    CoinWallet.instance.resetForTest();
    await CoinWallet.instance.load(now: DateTime(2026, 12, 7));
    rewardSource = _Ads();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: NameLettersCard(h: chart(3))))));
    expect(find.byKey(const Key('name_letters')), findsNothing);
    await tester.tap(find.byKey(const Key('unlock_names')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unlock_coins')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('name_letters')), findsOneWidget);
    expect(CoinWallet.instance.balance, 0);
  });

  test('apala: Ashtama Shani found with dates; dasha sandhi before a maha change', () {
    final h = chart(3);
    final moon = h.of(Graha.chandra).rashi;
    // Shani sits in the 8th from Chandra until 2027-06-01, then moves on.
    Map<Graha, double> pos(DateTime t) => {
          for (final g in Graha.values) g: ((moon + 2) % 12) * 30.0 + 5, // 3rd house: no apala
          Graha.shani: t.isBefore(DateTime.utc(2027, 6, 1)) ? ((moon + 7) % 12) * 30.0 + 5 : ((moon + 8) % 12) * 30.0 + 5,
        };
    final from = DateTime.utc(2026, 12, 7);
    final list = apalaPeriods(h, from, pos);
    final shani = list.where((p) => p.kind == ApalaKind.shani).toList();
    expect(shani.length, 1);
    expect(shani.single.name, contains('අෂ්ටම'));
    expect(shani.single.activeAt(from), isTrue);
    expect(shani.single.end.difference(DateTime.utc(2027, 6, 1)).inDays.abs(), lessThanOrEqualTo(2));
    expect(list.where((p) => p.kind == ApalaKind.rahu), isEmpty);
    for (final p in list.where((p) => p.kind == ApalaKind.dasha)) {
      expect(p.end.isAfter(p.start), isTrue);
    }
  });
}
