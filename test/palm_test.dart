import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_sheet.dart';
import 'package:hadahana/coins/coin_wallet.dart';
import 'package:hadahana/data/profile.dart';
import 'package:hadahana/palm/palm_data.dart';
import 'package:hadahana/palm/palm_reading.dart';
import 'package:hadahana/ui/palm_screen.dart';
import 'package:hadahana/ui/palm_sketch.dart';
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

/// Palm text is for fun: nothing about death, illness, length of life,
/// divorce, accidents or money troubles.
const _fearWords = ['මරණ', 'මැරෙ', 'ආයුෂ', 'අසනීප', 'ලෙඩ', 'රෝග', 'දික්කසාද', 'අනතුර', 'නරක', 'දෝෂ', 'අපල', 'විපත', 'නැති වෙ', 'කෙටි ජීවිත'];

final _me = Profile(
  id: 'me',
  name: 'Nimal',
  gender: Gender.male,
  year: 1990,
  month: 5,
  day: 15,
  hour: 10,
  minute: 0,
  placeName: 'Colombo',
  lat: 6.9,
  lon: 79.8,
  createdAt: DateTime(2026),
);

Iterable<String> _allText() sync* {
  yield palmDisclaimerSi;
  for (final g in palmGuide) {
    yield g.titleSi;
    yield g.body;
  }
  for (final q in palmQuestions) {
    yield q.askSi;
    for (final o in q.options) {
      yield o.si;
      yield o.short;
      yield o.full;
    }
  }
}

void main() {
  test('questions are well formed', () {
    final ids = <String>{};
    for (final q in palmQuestions) {
      expect(ids.add(q.id), isTrue, reason: q.id);
      expect(q.options.length, inInclusiveRange(2, 6), reason: q.id);
      final optionIds = q.options.map((o) => o.id).toSet();
      expect(optionIds.length, q.options.length, reason: q.id);
      expect(optionIds.contains(palmUnsure), isFalse);
      for (final o in q.options) {
        expect(o.graha, isNotNull, reason: '${q.id}/${o.id}');
        expect(o.full.length, greaterThan(o.short.length), reason: '${q.id}/${o.id}');
      }
    }
  });

  test('palm text has no fear words and no astrology jargon', () {
    for (final t in _allText()) {
      for (final w in [..._fearWords, ...jargon]) {
        expect(t.contains(w), isFalse, reason: '"$w" in: $t');
      }
    }
  });

  test('every drawing paints', () {
    final draws = [
      for (final g in palmGuide) g.draw,
      for (final q in palmQuestions) ...[q.draw, for (final o in q.options) o.draw],
    ];
    for (final d in draws) {
      expect(paintPalmForTest(d), isNotNull);
    }
  });

  test('answers: save format, "can\'t tell" left out', () {
    var a = const PalmAnswers().withHand(PalmHand.left);
    for (final q in palmQuestions) {
      a = a.withAnswer(q.id, q.id == 'fate' ? palmUnsure : q.options.first.id);
    }
    expect(a.complete, isTrue);
    expect(a.chosen.length, palmQuestions.length - 1);
    final b = PalmAnswers.fromJson(a.toJson());
    expect(b.hand, PalmHand.left);
    expect(b.answers, a.answers);
    final d = palmDrawOf(a);
    expect(d.fate, isNull);
    expect(d.longPalm, isFalse);
  });

  test('hand + lagna cards: one per graha, plain words', () {
    var a = const PalmAnswers();
    for (final q in palmQuestions) {
      a = a.withAnswer(q.id, q.options.last.id);
    }
    for (final lagna in [0, 3, 7, null]) {
      final cards = palmLagnaCards(a, chart(lagna));
      expect(cards, isNotEmpty);
      expect(cards.length, lessThanOrEqualTo(4));
      expect(cards.map((c) => c.graha).toSet().length, cards.length);
      for (final c in cards) {
        for (final w in [..._fearWords, ...jargon]) {
          expect(c.text.contains(w), isFalse, reason: '"$w" in: ${c.text}');
        }
      }
    }
  });

  testWidgets('self-check: answer all, then unlock the full report with coins', (tester) async {
    SharedPreferences.setMockInitialValues({'coins_started': true, 'coins_bonus_day': '2026-12-09', 'coins_balance': 25});
    CoinWallet.instance.resetForTest();
    await CoinWallet.instance.load(now: DateTime(2026, 12, 9));
    rewardSource = _Ads();
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: PalmHomeScreen(profile: _me, horoscope: chart(3))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('palm_disclaimer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('palm_start')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('palm_hand_right')));
    await tester.pumpAndSettle();
    for (final q in palmQuestions) {
      final key = q.id == 'mount' ? Key('palm_unsure_${q.id}') : Key('palm_opt_${q.id}_${q.options.first.id}');
      await tester.scrollUntilVisible(find.byKey(key), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    // Result: short lines free, full report locked.
    expect(find.text(palmQuestions.first.options.first.short), findsWidgets);
    expect(find.byKey(const Key('palm_full')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('unlock_palm')), 300);
    await tester.ensureVisible(find.byKey(const Key('unlock_palm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unlock_palm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unlock_coins')));
    await tester.pumpAndSettle();
    expect(CoinWallet.instance.balance, 25 - CoinRules.palmReportCost);
    expect(find.byKey(const Key('palm_full')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('palm_lagna')), 300);
    expect(find.byKey(const Key('palm_lagna')), findsOneWidget);

    // Answers were saved for this person.
    final saved = await PalmStore.load('me');
    expect(saved!.complete, isTrue);
    expect(saved.answers['mount'], palmUnsure);
  });

  testWidgets('guide pages step through', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PalmGuideScreen()));
    expect(find.text(palmGuide.first.title), findsOneWidget);
    await tester.tap(find.byKey(const Key('palm_guide_next')));
    await tester.pumpAndSettle();
    expect(find.text(palmGuide[1].title), findsOneWidget);
  });

  test('every guide picture is a real, bundled asset', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/palm/'), isTrue, reason: 'assets/palm/ must be listed in pubspec.yaml');
    final used = <String>{};
    for (final g in palmGuide) {
      for (final path in g.images) {
        expect(path.startsWith('assets/palm/') || path.startsWith('assets/art/'), isTrue, reason: path);
        expect(File(path).existsSync(), isTrue, reason: '${g.titleEn}: missing $path');
        used.add(path);
      }
    }
    // Answer pictures in the quiz.
    for (final k in palmOptionPictures) {
      used.add('assets/palm/opt_$k.webp');
    }
    // Every line and mount page has a picture (the "which hand" page still
    // uses the sketch).
    for (final g in palmGuide.where((g) => g.titleEn.contains('line') || g.titleEn.startsWith('Mount'))) {
      expect(g.images, isNotEmpty, reason: g.titleEn);
    }
    // No unused picture files left in the APK.
    final files = Directory('assets/palm').listSync().whereType<File>().map((f) => f.path.replaceAll(r'\\', '/')).toSet();
    expect(files, used.where((p) => p.startsWith('assets/palm/')).toSet());
  });

  testWidgets('guide page shows its picture', (tester) async {
    final i = palmGuide.indexWhere((g) => g.images.isNotEmpty);
    await tester.pumpWidget(MaterialApp(home: PalmGuideScreen(start: i)));
    final img = tester.widget<Image>(find.byType(Image).first);
    expect((img.image as AssetImage).assetName, palmGuide[i].images.first);
  });
}
