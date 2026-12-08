import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:hadahana/share/referral.dart';
import 'package:hadahana/share/share_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CoinWallet.instance.resetForTest();
  });

  test('invite link carries the code; code read back from a referrer', () async {
    await Referral.instance.load();
    final code = Referral.instance.code;
    expect(code.length, 6);
    expect(Referral.instance.link, contains('id=lk.hadahana.hadahana'));
    expect(Referral.instance.link, contains('referrer=ref%3D$code'));
    expect(Referral.codeIn('ref=ABC234'), 'ABC234');
    expect(Referral.codeIn('utm_source=google-play&utm_medium=organic'), isNull);
    expect(Referral.codeIn(null), isNull);
    // iPhone: no App Store id yet, so it falls back to the Play link.
    expect(appStoreId.isEmpty ? Referral.instance.linkFor(ios: true) : appStoreUrl, contains('referrer='));
    expect(Referral.instance.linkFor(ios: false), Referral.instance.link);
  });

  test('friend bonus once, not for your own code', () async {
    await Referral.instance.load();
    final w = CoinWallet.instance;
    expect(await Referral.instance.checkInstall(readReferrer: () async => 'ref=ZZZZ22'), CoinRules.friendBonus);
    expect(w.balance, CoinRules.friendBonus);
    expect(await Referral.instance.checkInstall(readReferrer: () async => 'ref=ZZZZ22'), 0);

    SharedPreferences.setMockInitialValues({});
    await Referral.instance.load();
    final own = Referral.instance.code;
    expect(await Referral.instance.checkInstall(readReferrer: () async => 'ref=$own'), 0);
  });

  test('share coins: a few times a day', () async {
    final d = DateTime(2026, 12, 8);
    for (var i = 0; i < CoinRules.sharesPerDay; i++) {
      expect(await Referral.instance.rewardShare(now: d), CoinRules.shareBonus);
    }
    expect(await Referral.instance.rewardShare(now: d), 0);
    expect(await Referral.instance.rewardShare(now: DateTime(2026, 12, 9)), CoinRules.shareBonus);
  });

  testWidgets('share card lays out', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: ShareCard(kicker: '2026 Dec 8', title: 'Title', body: 'Body text', stars: 4, lines: ['a', 'b'])),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('★★★★☆'), findsOneWidget);
  });
}
