import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/notify/notify_plan.dart';

import 'helpers.dart';
import 'today_test.dart' show fakePos;

void main() {
  test('morning palapala for the next 7 days, only in the future', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 9), pos: fakePos, h: chart(3), events: false);
    // 7 AM today has passed: tomorrow .. 6 days later.
    expect(plan.length, 6);
    expect(plan.first.at, DateTime(2026, 12, 8, 7));
    expect(plan.first.title, contains('test ගේ අද'));
    expect(plan.first.body, contains('රාහු කාලය'));
    expect(plan.map((n) => n.id).toSet().length, plan.length);
  });

  test('without a saved horoscope: litha only', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, events: false);
    expect(plan.length, 7);
    expect(plan.first.title, 'අද ලිත');
  });

  test('poya reminder the evening before', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, daily: false);
    final poya = plan.where((n) => n.id >= 300).toList();
    expect(poya, isNotEmpty);
    expect(poya.first.at.hour, 18);
    expect(poya.first.title, contains('පොහොය'));
  });
}
