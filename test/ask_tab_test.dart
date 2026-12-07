import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/chat/answers.dart';
import 'package:hadahana/chat/answers_si.dart';
import 'package:hadahana/chat/intents.dart';
import 'package:hadahana/palapala/palapala.dart';
import 'package:hadahana/ui/ask_tab.dart';

import 'helpers.dart';

void main() {
  final sections = buildPalapala(chart(0), now: DateTime.utc(2026, 12, 7));
  final opened = <PalapalaGroup>[];

  Future<void> pump(WidgetTester t) async {
    opened.clear();
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: AskTab(sections: sections, name: 'Nimal', onMore: opened.add)),
    ));
  }

  int bubbles(WidgetTester t) => t.widgetList(find.byKey(const ValueKey('bubble'), skipOffstage: false)).length;

  Future<void> send(WidgetTester t, String text) async {
    await t.enterText(find.byType(TextField), text);
    await t.tap(find.byKey(const Key('ask-send')));
    await t.pumpAndSettle();
  }

  testWidgets('welcome, then a question button answers', (t) async {
    await pump(t);
    expect(find.textContaining('Nimal'), findsOneWidget);
    await t.tap(find.text(ChatIntent.career.question));
    await t.pumpAndSettle();
    final answer = answerFor(ChatIntent.career, sections).text;
    expect(find.text(answer, skipOffstage: false), findsOneWidget);
    await t.tap(find.text(chatMore).last);
    expect(opened, [PalapalaGroup.career]);
  });

  testWidgets('typed questions, unknown text and empty input', (t) async {
    await pump(t);
    await send(t, 'kasada kawadda');
    expect(find.text(answerFor(ChatIntent.marriage, sections).text, skipOffstage: false), findsOneWidget);
    await send(t, 'xyz');
    expect(find.text(chatUnknown, skipOffstage: false), findsOneWidget);
    final before = bubbles(t);
    await send(t, '   ');
    expect(bubbles(t), before);
  });
}
