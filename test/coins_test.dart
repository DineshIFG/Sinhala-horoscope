import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_sheet.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAds extends RewardSource {
  _FakeAds({this.adReady = true, this.watch = true});
  bool adReady;
  bool watch;
  int shown = 0;
  @override
  bool get supported => true;
  @override
  bool get ready => adReady;
  @override
  void load() {}
  @override
  Future<bool> show() async {
    shown++;
    return watch;
  }
}

Future<void> _fresh([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  CoinWallet.instance.resetForTest();
}

void main() {
  final day1 = DateTime(2026, 12, 7, 9);
  final day2 = DateTime(2026, 12, 8, 9);

  test('first open: welcome + daily bonus; same day again: nothing more', () async {
    await _fresh();
    final w = CoinWallet.instance;
    await w.load(now: day1);
    expect(w.balance, CoinRules.welcomeBonus + CoinRules.dailyBonus);
    w.resetForTest();
    await w.load(now: day1);
    expect(w.balance, CoinRules.welcomeBonus + CoinRules.dailyBonus);
    expect(w.lastDailyBonus, 0);
    w.resetForTest();
    await w.load(now: day2);
    expect(w.balance, CoinRules.welcomeBonus + 2 * CoinRules.dailyBonus);
  });

  test('7 days in a row gives the streak bonus; a missed day starts again', () async {
    await _fresh();
    final w = CoinWallet.instance;
    var expected = CoinRules.welcomeBonus;
    for (var d = 0; d < CoinRules.streakDays; d++) {
      w.resetForTest();
      await w.load(now: DateTime(2026, 12, 1 + d, 9));
      expected += CoinRules.dailyBonus;
      expect(w.streak, d + 1);
    }
    expected += CoinRules.streakBonus;
    expect(w.lastStreakBonus, CoinRules.streakBonus);
    expect(w.balance, expected);
    w.resetForTest();
    await w.load(now: DateTime(2026, 12, 10, 9)); // skipped the 8th
    expect(w.streak, 1);
    expect(w.lastStreakBonus, 0);
  });

  test('rewarded ads pay up to the daily cap', () async {
    await _fresh();
    final w = CoinWallet.instance;
    await w.load(now: day1);
    final start = w.balance;
    for (var i = 0; i < CoinRules.adsPerDay; i++) {
      expect(await w.rewardAd(now: day1), CoinRules.perAd);
    }
    expect(await w.rewardAd(now: day1), 0);
    expect(w.balance, start + CoinRules.adsPerDay * CoinRules.perAd);
    expect(await w.adsLeftToday(now: day2), CoinRules.adsPerDay);
  });

  test('unlock spends coins once and survives a restart', () async {
    await _fresh();
    final w = CoinWallet.instance;
    await w.load(now: day1); // 25 coins
    expect(await w.unlock('pdf:a', 20), isTrue);
    expect(w.balance, 5);
    expect(await w.unlock('pdf:a', 20), isTrue); // free the second time
    expect(w.balance, 5);
    expect(await w.unlock('pdf:b', 20), isFalse);
    w.resetForTest();
    await w.load(now: day1);
    expect(w.isUnlocked('pdf:a'), isTrue);
    expect(w.isUnlocked('pdf:b'), isFalse);
    expect(w.balance, 5);
  });

  Future<bool?> openUnlock(WidgetTester tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await ensureUnlocked(context, key: 'pdf:x', cost: 20, what: 'PDF'),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('watch one ad: unlocks straight away, no coins spent', (tester) async {
    await _fresh({'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 12});
    await CoinWallet.instance.load(now: day1);
    final ads = rewardSource = _FakeAds();
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await ensureUnlocked(context, key: 'pdf:x', cost: 20, what: 'PDF'),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    // 12 < 20: the coin button is off, but the ad button still unlocks.
    expect(tester.widget<OutlinedButton>(find.byKey(const Key('unlock_coins'))).onPressed, isNull);
    expect(find.byKey(const Key('watch_ad')), findsNothing);
    await tester.tap(find.byKey(const Key('unlock_ad')));
    await tester.pumpAndSettle();
    expect(ads.shown, 1);
    expect(result, isTrue);
    expect(CoinWallet.instance.balance, 12);
    expect(CoinWallet.instance.isUnlocked('pdf:x'), isTrue);
  });

  testWidgets('enough coins: can still pay with coins', (tester) async {
    await _fresh({'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 25});
    await CoinWallet.instance.load(now: day1);
    final ads = rewardSource = _FakeAds();
    await openUnlock(tester);
    await tester.tap(find.byKey(const Key('unlock_coins')));
    await tester.pumpAndSettle();
    expect(ads.shown, 0);
    expect(CoinWallet.instance.balance, 5);
    expect(CoinWallet.instance.isUnlocked('pdf:x'), isTrue);
  });

  testWidgets('ad closed early does not unlock', (tester) async {
    await _fresh({'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 0});
    await CoinWallet.instance.load(now: day1);
    rewardSource = _FakeAds(watch: false);
    await openUnlock(tester);
    await tester.tap(find.byKey(const Key('unlock_ad')));
    await tester.pumpAndSettle();
    expect(CoinWallet.instance.isUnlocked('pdf:x'), isFalse);
    expect(find.byKey(const Key('unlock_ad')), findsOneWidget); // sheet still open
  });

  testWidgets('no ad available and not enough coins: free this time', (tester) async {
    await _fresh({'coins_started': true, 'coins_bonus_day': '2026-12-07', 'coins_balance': 0});
    await CoinWallet.instance.load(now: day1);
    rewardSource = _FakeAds(adReady: false);
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await ensureUnlocked(context, key: 'pdf:y', cost: 20, what: 'PDF'),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unlock_free')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(CoinWallet.instance.isUnlocked('pdf:y'), isTrue);
  });
}
