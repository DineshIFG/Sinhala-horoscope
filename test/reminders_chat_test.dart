import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/chat/answers.dart';
import 'package:hadahana/chat/chat_day.dart';
import 'package:hadahana/chat/chat_store.dart';
import 'package:hadahana/chat/intents.dart';
import 'package:hadahana/i18n/lang.dart';
import 'package:hadahana/notify/nakath_reminders.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'today_test.dart' show fakePos;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => LangController.instance.setForTest(Lang.si));

  test('questions about a day', () {
    const cases = {
      'ada mata kohomada': ChatIntent.today,
      'heta kohomada': ChatIntent.tomorrow,
      'ada rahu kalaya keeyatada': ChatIntent.rahu,
      'අද රාහු කාලය කීයටද?': ChatIntent.rahu,
      'aluth wedak patan ganna hoda dawasak kawadada': ChatIntent.goodDay,
    };
    cases.forEach((t, i) => expect(detectIntent(t), i, reason: t));
    final day = ChatDay(h: chart(3), today: DateTime(2026, 12, 7), pos: fakePos);
    for (final i in ChatIntent.values.where((i) => i.daily)) {
      expect(answerFor(i, const [], day: day).text, isNotEmpty);
    }
    expect(answerFor(ChatIntent.today, const [], day: day).text, isNot(answerFor(ChatIntent.tomorrow, const [], day: day).text));
  });

  test('English and Tamil answers have no Sinhala in them', () {
    final sinhala = RegExp('[\u0D80-\u0DFF]');
    final sections = buildPalapala(chart(0), now: DateTime.utc(2026, 12, 7));
    final day = ChatDay(h: chart(0), today: DateTime(2026, 12, 7), pos: fakePos);
    for (final l in [Lang.en, Lang.ta]) {
      LangController.instance.setForTest(l);
      for (final i in [...ChatIntent.values, null]) {
        expect(answerFor(i, sections, day: day).text, isNot(matches(sinhala)), reason: '$l $i');
      }
    }
  });

  test('conversation is kept per person, newest 40', () async {
    await ChatStore.save('a', [for (var i = 0; i < 50; i++) ChatMessage('$i', fromUser: i.isEven)]);
    final back = await ChatStore.load('a');
    expect(back.length, ChatStore.maxMessages);
    expect(back.last.text, '49');
    expect(await ChatStore.load('b'), isEmpty);
    await ChatStore.clear('a');
    expect(await ChatStore.load('a'), isEmpty);
  });

  test('nakath reminders: evening before and an hour before', () async {
    final r = NakathReminder(title: 'X', start: DateTime(2027, 1, 10, 9), end: DateTime(2027, 1, 10, 10));
    final plan = planNakathReminders([r], DateTime(2027, 1, 1));
    expect(plan.map((n) => n.at), [DateTime(2027, 1, 9, 18), DateTime(2027, 1, 10, 8)]);
    expect(planNakathReminders([r], DateTime(2027, 1, 10, 7)).length, 1);
    final s = NakathReminders.instance;
    await s.load(now: DateTime(2027, 1, 1));
    await s.toggle(r);
    await s.load(now: DateTime(2027, 1, 2));
    expect(s.has(r), isTrue);
    await s.load(now: DateTime(2027, 2, 1)); // past ones go away
    expect(s.items, isEmpty);
  });
}
