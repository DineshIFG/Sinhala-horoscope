import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/chat/answers_si.dart';
import 'package:hadahana/data/profile.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/data/relation.dart';
import 'package:hadahana/i18n/lang.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:hadahana/ui/app_scope.dart';
import 'package:hadahana/ui/ask_tab.dart';
import 'package:hadahana/ui/home_screen.dart';
import 'package:hadahana/ui/start_guide.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Profile _p(String id, String name, {Relation? relation}) => Profile(
    id: id, name: name, gender: Gender.male, year: 1990, month: 5, day: 15, hour: 10, minute: 30,
    placeName: 'Colombo', lat: 6.93, lon: 79.85, createdAt: DateTime(2026), relation: relation);

Future<ProfileStore> _store(List<Profile> ps) async {
  final s = ProfileStore();
  await s.load();
  for (final p in ps.reversed) {
    await s.save(p);
  }
  return s;
}

Future<void> _pump(WidgetTester t, ProfileStore store, {int? tab}) async {
  t.view.physicalSize = const Size(1200, 3000); // a tall phone: whole page built
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(AppScope(store: store, child: MaterialApp(home: HomeScreen(initialTab: tab))));
  await t.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LangController.instance.setForTest(Lang.si, chosen: true);
    await StartGuide.instance.load();
  });

  test('me = the chart marked "me"; family = everyone else', () {
    final all = [_p('a', 'Amma', relation: Relation.mother), _p('b', 'Nimal', relation: Relation.self), _p('c', 'Old')];
    expect(myProfile(all)?.id, 'b');
    expect(familyProfiles(all).map((p) => p.id), ['a', 'c']);
    expect(myProfile([_p('c', 'Old')]), isNull);
    expect(_p('c', 'Old').withRelation(Relation.self).relation, Relation.self);
  });

  testWidgets('first start opens "මගේ" with the how-to-start guide', (t) async {
    await _pump(t, await _store([]));
    for (final label in ['අද', 'මගේ', 'පවුල', 'පොරොන්දම්', 'ප්‍රශ්න']) {
      expect(find.descendant(of: find.byKey(const Key('home_nav')), matching: find.text(label)), findsOneWidget);
    }
    expect(find.byKey(const Key('start_guide')), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget); // language already chosen
    expect(find.byKey(const Key('add_me')), findsOneWidget);
    // Nothing on the home tabs mentions AI.
    expect(find.textContaining('AI'), findsNothing);

    await t.tap(find.byKey(const Key('guide_hide')));
    await t.pump();
    expect(find.byKey(const Key('start_guide')), findsNothing);
    expect((await SharedPreferences.getInstance()).getBool('guide_hidden'), isTrue);
  });

  testWidgets('family and questions tabs when nothing is saved', (t) async {
    await _pump(t, await _store([]));
    await t.tap(find.text('පවුල'));
    await t.pump();
    expect(find.text('තවම කවුරුත් නැහැ'), findsOneWidget);
    expect(find.byKey(const Key('add-profile')), findsOneWidget);

    await t.tap(find.text('ප්‍රශ්න'));
    await t.pump();
    expect(find.byKey(const Key('ask_note')), findsOneWidget);
    expect(find.text('ප්‍රශ්න අහන්න කලින් ඔයාගේ උපන් විස්තර දාන්න.'), findsOneWidget);
    expect(find.byKey(const Key('add-profile')), findsNothing);
  });

  testWidgets('an earlier chart can be marked as "me"', (t) async {
    final store = await _store([_p('c', 'Kamal')]);
    await _pump(t, store, tab: 1);
    expect(find.byKey(const Key('add_me')), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Kamal'), findsOneWidget);
    await t.ensureVisible(find.widgetWithText(ActionChip, 'Kamal'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ActionChip, 'Kamal'));
    await t.pumpAndSettle();
    expect(myProfile(store.items)?.id, 'c');
    expect(find.byKey(const Key('my_chart')), findsOneWidget);
    expect(find.byKey(const Key('add_me')), findsNothing);
  });

  testWidgets('settings opens from the gear on top', (t) async {
    await _pump(t, await _store([]));
    await t.tap(find.byKey(const Key('open_settings')));
    await t.pumpAndSettle();
    expect(find.text('සැකසුම්'), findsWidgets);
  });

  testWidgets('questions page: no answer until the daily chart check passes', (t) async {
    final sections = buildPalapala(chart(0), now: DateTime.utc(2026, 12, 7));
    var allow = false;
    var asked = 0;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AskTab(
          sections: sections,
          name: 'Nimal',
          onMore: (_) {},
          beforeFirstAsk: () async {
            asked++;
            return allow;
          },
        ),
      ),
    ));
    int bubbles() => t.widgetList(find.byKey(const ValueKey('bubble'), skipOffstage: false)).length;
    expect(bubbles(), 1); // welcome
    await t.tap(find.byType(ActionChip).first);
    await t.pumpAndSettle();
    expect(bubbles(), 1);
    allow = true;
    await t.tap(find.byType(ActionChip).first);
    await t.pumpAndSettle();
    expect(bubbles(), 3);
    await t.tap(find.byType(ActionChip).first);
    await t.pumpAndSettle();
    expect(asked, 2); // asked only until it passed once
  });

  test('question texts are honest: ready-written answers, no AI claim', () {
    for (final s in [chatTabLabel, chatWelcome, chatHelp, chatUnknown, chatNote]) {
      expect(s, isNot(contains('AI')));
      expect(s, isNot(contains('chat')));
    }
    expect(chatWelcome, contains('කලින්ම ලියලා'));
    expect(chatNote, contains('මඟපෙන්වීම්'));
  });
}
