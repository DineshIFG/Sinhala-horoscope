import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/avurudu.dart';
import 'package:hadahana/ui/avurudu_screen.dart';

void main() {
  test('2027 data: dawn inside punya kalaya, items in date order', () {
    final y = avurudu2027;
    final punya = y.items.firstWhere((i) => i.key == 'punya');
    expect(y.dawn.isAfter(punya.at!) && y.dawn.isBefore(punya.until!), isTrue);
    for (var k = 1; k < y.items.length; k++) {
      expect(y.items[k].day.isBefore(y.items[k - 1].day), isFalse);
    }
    expect(currentAvurudu(DateTime(2026, 12, 8)), y);
    expect(currentAvurudu(DateTime(2026, 6, 1)), isNull);
    expect(currentAvurudu(DateTime(2027, 5, 1)), isNull);
  });

  testWidgets('screen shows the countdown and every item', (tester) async {
    await tester.pumpWidget(MaterialApp(home: AvuruduScreen(year: avurudu2027, now: DateTime(2026, 12, 8, 10))));
    expect(find.text('තව දවස් 127 යි'), findsOneWidget);
    expect(find.text('15:29'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('avurudu_leave_work')), 300);
    expect(find.text('06:15'), findsOneWidget);
  });
}
