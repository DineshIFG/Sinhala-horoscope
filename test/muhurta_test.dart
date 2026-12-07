import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/coins/coin_sheet.dart';
import 'package:hadahana/data/profile_store.dart';
import 'package:hadahana/engine/muhurta.dart';
import 'package:hadahana/ui/app_scope.dart';
import 'package:hadahana/ui/muhurta_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'today_test.dart' show fakePos;

void main() {
  test('every window keeps the rules; people filter only removes windows', () {
    final all = findMuhurta(MuhurtaEvent.wahana, DateTime(2026, 12, 8), 60, fakePos);
    expect(all, isNotEmpty);
    for (final w in all) {
      expect(MuhurtaEvent.wahana.nakath, contains(w.nakath));
      expect(MuhurtaEvent.wahana.weekdays, contains(w.day.weekday));
      expect(riktaTithi, isNot(contains(w.tithi)));
    }
    final some = findMuhurta(MuhurtaEvent.wahana, DateTime(2026, 12, 8), 60, fakePos, people: [chart(3)]);
    expect(some.length, lessThanOrEqualTo(all.length));
    for (var i = 1; i < all.length; i++) {
      expect(all[i - 1].score, greaterThanOrEqualTo(all[i].score));
    }
  });

  testWidgets('screen: search shows results, first one free', (tester) async {
    SharedPreferences.setMockInitialValues({});
    rewardSource = const RewardSource(); // no ads in tests: everything free
    final store = ProfileStore();
    await store.load();
    await tester.pumpWidget(AppScope(
      store: store,
      child: MaterialApp(home: MuhurtaScreen(positionsAt: fakePos, today: DateTime(2026, 12, 7))),
    ));
    await tester.tap(find.byKey(const Key('muhurta_search')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('හොඳම නැකත්'), findsOneWidget);
  });
}
