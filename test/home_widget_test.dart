import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/widget/home_widget_sync.dart';

import 'helpers.dart';
import 'today_test.dart' show fakePos;

void main() {
  test('widget text for 7 days, keyed by date', () {
    final days = widgetDays(now: DateTime(2026, 12, 30, 22), pos: fakePos, h: chart(3));
    expect(days.length, 7);
    expect(days.first.date, '2026-12-30');
    expect(days.last.date, '2027-01-05');
    expect(days.first.title, startsWith('test'));
    expect(days.first.title, contains('★'));
    expect(days.first.rahu, contains('රාහු කාලය'));
    final noChart = widgetDays(now: DateTime(2026, 12, 30), pos: fakePos, days: 1);
    expect(noChart.single.title, contains('නැකත'));
  });
}
