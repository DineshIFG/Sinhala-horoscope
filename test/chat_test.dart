import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/chat/answers.dart';
import 'package:hadahana/chat/intents.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/palapala/palapala.dart';

import 'helpers.dart';

void main() {
  test('intent matching', () {
    const cases = {
      'මට රැකියාවක් කවදාද': ChatIntent.career,
      'rassawak labenne kawadda': ChatIntent.career,
      'kasada kawadda': ChatIntent.marriage,
      'salli': ChatIntent.finance,
      'vibhaga pass wenawada': ChatIntent.education,
      'ledak hadenawada': ChatIntent.health,
      'me awurudda kohomada': ChatIntent.now,
      'mama kohomada': ChatIntent.me,
      'hello': ChatIntent.greeting,
      'help': ChatIntent.help,
      'rassawa labena kalaya': ChatIntent.career,
      'විවාහය කවදාද?': ChatIntent.marriage,
      'Job eka kohomada': ChatIntent.career,
    };
    cases.forEach((text, intent) {
      expect(detectIntent(text), intent, reason: text);
    });
    expect(detectIntent('mata danna ona'), isNull);
    expect(detectIntent('   '), isNull);
    expect(detectIntent(''), isNull);
  });

  test('every topic has a question label', () {
    for (final i in ChatIntent.values) {
      if (i == ChatIntent.greeting || i == ChatIntent.help) continue;
      expect(i.question, isNotEmpty, reason: i.name);
    }
    expect(ChatIntent.career.area?.name, 'career');
    expect(ChatIntent.now.area, isNull);
  });

  test('every topic answers in plain words for many charts', () {
    final transits = {for (final g in Graha.values) g: (g.index * 67.0) % 360};
    for (var shift = 0.0; shift < 360; shift += 60) {
      for (final lagna in [null, 0, 6]) {
        for (final female in [null, true]) {
          for (final tr in [transits, null]) {
            final sections = buildPalapala(chart(lagna, shift: shift, female: female),
                now: DateTime.utc(2026, 12, 7), transits: tr);
            for (final i in [...ChatIntent.values, null]) {
              final a = answerFor(i, sections);
              expect(a.text.trim(), isNotEmpty, reason: '$i');
              expect(a.text, isNot(contains('{')), reason: a.text);
              for (final w in jargon) {
                expect(a.text, isNot(contains(w)), reason: '"$w" in: ${a.text}');
              }
              final area = i?.area;
              expect(a.more, area == null ? anyOf(isNull, PalapalaGroup.general) : PalapalaGroup.of(area));
            }
          }
        }
      }
    }
  });

  test('area answer uses the same summary as the palapala tab', () {
    final sections = buildPalapala(chart(0), now: DateTime.utc(2026, 12, 7));
    final career = sections.singleWhere((s) => s.group == PalapalaGroup.career && s.stars != null);
    final summary = career.items.singleWhere((i) => i.heading == 'සාරාංශය').text;
    expect(answerFor(ChatIntent.career, sections).text, contains(summary));
    expect(answerFor(null, sections).more, isNull);
    expect(answerFor(ChatIntent.greeting, sections).more, isNull);
  });
}
