import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/i18n/lang.dart';
import 'package:hadahana/main.dart';
import 'package:hadahana/ui/home_screen.dart';
import 'package:hadahana/ui/language_pick_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => LangController.instance.setForTest(Lang.si));

  test('phone language is preselected, else Sinhala', () {
    expect(LangController.deviceLang([const Locale('ta', 'LK')]), Lang.ta);
    expect(LangController.deviceLang([const Locale('fr'), const Locale('en', 'GB')]), Lang.en);
    expect(LangController.deviceLang([const Locale('si', 'LK')]), Lang.si);
    expect(LangController.deviceLang([const Locale('de')]), Lang.si);
  });

  test('first start needs a choice; saved language or flag skips it', () async {
    SharedPreferences.setMockInitialValues({});
    await LangController.instance.load();
    expect(LangController.instance.chosen, isFalse);

    // Someone who already picked a language in Settings (older version).
    SharedPreferences.setMockInitialValues({'app_lang': 'en'});
    await LangController.instance.load();
    expect(LangController.instance.chosen, isTrue);
    expect(LangController.instance.lang, Lang.en);

    SharedPreferences.setMockInitialValues({});
    await LangController.instance.load();
    await LangController.instance.choose(Lang.ta);
    await LangController.instance.load(); // next start
    expect(LangController.instance.chosen, isTrue);
    expect(LangController.instance.lang, Lang.ta);
  });

  testWidgets('first launch: pick Tamil, then the home screen opens in Tamil', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LangController.instance.load();
    LangController.instance.setForTest(Lang.si, chosen: false);
    final store = ProfileStore();
    await store.load();
    var started = 0;

    await tester.pumpWidget(HadahanaApp(store: store, onLanguageChosen: () => started++));
    expect(find.byType(LanguagePickScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    // Each language is shown in its own script.
    expect(find.text('සිංහල'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('தமிழ்'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-ta')));
    await tester.pump();
    expect(find.text('தொடரவும்'), findsOneWidget); // button follows the selection

    await tester.tap(find.byKey(const Key('lang-continue')));
    await tester.pumpAndSettle();

    expect(LangController.instance.lang, Lang.ta);
    expect(LangController.instance.chosen, isTrue);
    expect(started, 1);
    expect(find.byType(LanguagePickScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('குடும்பம்'), findsOneWidget); // "Family" tab in Tamil

    final p = await SharedPreferences.getInstance();
    expect(p.getString('app_lang'), 'ta');
    expect(p.getBool('lang_chosen'), isTrue);
  });

  testWidgets('later starts go straight to the home screen', (tester) async {
    SharedPreferences.setMockInitialValues({'app_lang': 'si', 'lang_chosen': true});
    await LangController.instance.load();
    final store = ProfileStore();
    await store.load();
    await tester.pumpWidget(HadahanaApp(store: store));
    expect(find.byType(LanguagePickScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('picker fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(size: Size(320, 560), textScaler: TextScaler.linear(1.3)),
      child: const MaterialApp(home: LanguagePickScreen(initial: Lang.en)),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('Continue'), findsOneWidget);
  });
}
