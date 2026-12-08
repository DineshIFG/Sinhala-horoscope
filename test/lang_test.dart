import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/i18n/lang.dart';
import 'package:hadahana/notify/notify_plan.dart';
import 'package:hadahana/palapala/daily.dart';
import 'package:hadahana/palapala/remedies.dart';
import 'package:hadahana/ui/app_scope.dart';
import 'package:hadahana/ui/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'today_test.dart' show fakePos;

void main() {
  tearDown(() => LangController.instance.setForTest(Lang.si));

  test('names in each language', () {
    LangController.instance.setForTest(Lang.en);
    expect(rashiL[0], 'Mesha');
    expect(nakathL[26], 'Revati');
    expect(Graha.guru.loc, 'Jupiter');
    expect(weekdayL[1], 'Monday');
    expect(tr('අද', 'Today', 'இன்று'), 'Today');
    LangController.instance.setForTest(Lang.ta);
    expect(rashiL[11], 'மீனம்');
    expect(Graha.shani.loc, 'சனி');
    expect(porondamNameL('rajju', 'රජ්ජු පොරොන්දම'), 'ரஜ்ஜு பொருத்தம்');
    LangController.instance.setForTest(Lang.si);
    expect(rashiL[0], 'මේෂ');
    expect(Graha.guru.loc, 'ගුරු');
  });

  test('daily palapala, remedies and notifications follow the language', () {
    LangController.instance.setForTest(Lang.ta);
    final r = dailyForLagna(0, 0);
    expect(r.text, moonHouseTextTa[0]);
    expect(r.colour, 'சிவப்பு');
    expect(grahaRemedy(Graha.shani).day, 'சனி');
    final n = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, events: false);
    expect(n.first.title, 'இன்றைய பஞ்சாங்கம்');
    LangController.instance.setForTest(Lang.en);
    expect(dailyForLagna(0, 0).text, moonHouseTextEn[0]);
    expect(grahaRemedy(Graha.shani).title, 'Remedies for Saturn');
    LangController.instance.setForTest(Lang.si);
    expect(dailyForLagna(0, 0).text, moonHouseText[0].$2);
  });

  testWidgets('today screen in English', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LangController.instance.setForTest(Lang.en);
    final store = ProfileStore();
    await store.load();
    await tester.pumpWidget(AppScope(
      store: store,
      child: MaterialApp(home: Scaffold(body: TodayScreen(positionsAt: fakePos, today: DateTime(2026, 12, 7)))),
    ));
    expect(find.text('2026 December 7'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.textContaining('Rahu kalam', findRichText: true), findsWidgets);
  });
}
