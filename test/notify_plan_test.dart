import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/notify/notify_open.dart';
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

  test('family: one notification per person per day, labelled', () {
    final plan = planNotifications(
      now: DateTime(2026, 12, 7, 5),
      pos: fakePos,
      people: [NotifyPerson(chart(3), label: 'මම'), NotifyPerson(chart(7), label: 'අම්මා')],
      events: false,
    );
    expect(plan.length, 14);
    expect(plan.map((n) => n.id).toSet().length, 14);
    expect(plan.where((n) => n.title.startsWith('අම්මා (test) ගේ අද')).length, 7);
    // Litha only in the first person's message.
    expect(plan.firstWhere((n) => n.title.startsWith('මම')).body, contains('රාහු කාලය'));
    expect(plan.firstWhere((n) => n.title.startsWith('අම්මා')).body, isNot(contains('රාහු කාලය')));
    expect(plan.first.body, contains('සුබ අංකය'));
  });

  test('without a saved horoscope: litha only', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, events: false);
    expect(plan.length, 7);
    expect(plan.first.title, 'අද ලිත');
  });

  test('Rahu kalaya alert 15 minutes before, only when on', () {
    expect(planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, daily: false, events: false), isEmpty);
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, daily: false, events: false, rahuAlert: true);
    expect(plan.length, 7);
    expect(plan.every((n) => n.id >= 400 && n.id < 410), isTrue);
    expect(plan.first.title, contains('රාහු කාලය'));
    expect(plan.first.at.minute % 15 == 0 || plan.first.at.isAfter(DateTime(2026, 12, 7, 5)), isTrue);
  });

  test('birthday on the morning of the day, with the age', () {
    final plan = planNotifications(
      now: DateTime(2026, 12, 7, 5),
      pos: fakePos,
      people: [NotifyPerson(chart(3, born: DateTime.utc(1990, 12, 20, 5)), label: 'අම්මා')],
      daily: false,
      events: false,
    );
    expect(plan.length, 1);
    expect(plan.single.at, DateTime(2026, 12, 20, 8, 30));
    expect(plan.single.title, contains('උපන්දිනය'));
    expect(plan.single.body, contains('36'));
    expect(planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, people: [NotifyPerson(chart(3, born: DateTime.utc(1990, 12, 20, 5)))], daily: false, events: false, birthdays: false), isEmpty);
  });

  test('Avurudu nekath reminders 30 minutes before, only near the time', () {
    expect(planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, daily: false).where((n) => n.id >= 600), isEmpty);
    final plan = planNotifications(now: DateTime(2027, 4, 1, 5), pos: fakePos, daily: false).where((n) => n.id >= 600).toList();
    expect(plan.map((n) => n.at), contains(DateTime(2027, 4, 14, 14, 59)));
    expect(plan.firstWhere((n) => n.at == DateTime(2027, 4, 17, 6, 34)).body, contains('නිල්'));
  });

  test('poya reminder the evening before', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, daily: false);
    final poya = plan.where((n) => n.id >= 300).toList();
    expect(poya, isNotEmpty);
    expect(poya.first.at.hour, 18);
    expect(poya.first.title, contains('පොහොය'));
  });

  test('iOS: keep only the soonest notifications, in time order', () {
    PlannedNotification n(int id, int day) =>
        PlannedNotification(id: id, at: DateTime(2026, 12, day, 7), title: 't', body: 'b');
    final plan = [for (var i = 0; i < 80; i++) n(i, 1 + (79 - i) % 28)];
    final kept = soonestFirst(plan, iosPendingLimit);
    expect(kept.length, iosPendingLimit);
    for (var i = 1; i < kept.length; i++) {
      expect(kept[i].at.isBefore(kept[i - 1].at), isFalse);
    }
    expect(soonestFirst(plan.take(3).toList(), 60).length, 3);
  });

  test('evening message about tomorrow, and two come-back reminders', () {
    final now = DateTime(2026, 12, 7, 20);
    final plan = planNotifications(
        now: now, pos: fakePos, people: [NotifyPerson(chart(3), id: 'a')], daily: false, events: false, birthdays: false, evening: true, comeBack: true);
    final evening = plan.where((n) => n.id >= 700 && n.id < 710).toList();
    expect(evening.length, 6); // 19:30 today has passed
    expect(evening.first.at, DateTime(2026, 12, 8, 19, 30));
    expect(evening.first.payload, NotifyTarget.tomorrow);
    final back = plan.where((n) => n.id >= 800).toList();
    expect(back.map((n) => n.at.day), [17, 28]);
  });

  test('a morning message opens that person', () {
    final plan = planNotifications(now: DateTime(2026, 12, 7, 5), pos: fakePos, people: [NotifyPerson(chart(3), id: 'a')], events: false);
    expect(plan.first.payload, 'today:a');
  });
}
