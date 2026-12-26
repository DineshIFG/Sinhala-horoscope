import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/diary.dart';
import 'package:hadahana/ui/avurudu_screen.dart';
import 'package:hadahana/ui/diary_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('diary keeps the mood and counts matches in a month', () async {
    SharedPreferences.setMockInitialValues({});
    final d = Diary.instance;
    await d.load();
    await d.mark(DateTime(2027, 1, 5), DayMood.good, 5);
    await d.mark(DateTime(2027, 1, 6), DayMood.good, 1);
    await d.mark(DateTime(2027, 2, 1), DayMood.okay, 3);
    await d.load();
    expect(d[DateTime(2027, 1, 5)]?.mood, DayMood.good);
    expect(d.month(2027, 1), (2, 1));
    expect(d.month(2027, 2), (1, 1));
  });

  testWidgets('the question shows only in the evening', (t) async {
    SharedPreferences.setMockInitialValues({});
    await Diary.instance.load();
    Widget card(int hour) => MaterialApp(home: Scaffold(body: DiaryCard(day: DateTime(2027, 1, 5), stars: 4, hour: hour)));
    await t.pumpWidget(card(10));
    expect(find.byKey(const Key('diary_card')), findsNothing);
    await t.pumpWidget(card(18));
    await t.tap(find.byKey(const Key('mood_good')));
    await t.pump();
    expect(Diary.instance[DateTime(2027, 1, 5)]?.mood, DayMood.good);
  });

  test('days left to the New Year are calendar days', () {
    final dawn = DateTime(2027, 4, 14, 15, 29);
    expect(avuruduLeft(dawn, DateTime(2027, 4, 13)), contains('1'));
    expect(avuruduLeft(dawn, DateTime(2027, 4, 14)), 'අද අලුත් අවුරුද්ද!');
    expect(avuruduLeft(dawn, DateTime(2027, 4, 15)), contains('සුබ'));
  });
}
