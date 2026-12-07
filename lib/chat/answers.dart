import '../palapala/areas_si.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import 'answers_si.dart';
import 'intents.dart';

/// One bot reply. [more] is the palapala group to open for the full reading.
class ChatAnswer {
  const ChatAnswer(this.text, {this.more});
  final String text;
  final PalapalaGroup? more;
}

/// Answers [intent] (null = not understood) from the palapala already built
/// for this chart, so the chat never disagrees with the පලාපල tab.
ChatAnswer answerFor(ChatIntent? intent, List<PalapalaSection> sections) {
  PalapalaSection? byIntro(String intro) {
    for (final s in sections) {
      if (s.intro == intro) return s;
    }
    return null;
  }

  String? item(PalapalaSection? s, String heading) {
    if (s == null) return null;
    for (final i in s.items) {
      if (i.heading == heading) return i.text;
    }
    return null;
  }

  final area = intent?.area;
  if (area != null) {
    final group = PalapalaGroup.of(area);
    final s = sections.firstWhere((s) => s.group == group && s.stars != null);
    final future = s.items.indexWhere((i) => i.heading == labelFuture);
    final advice = s.items.indexWhere((i) => i.heading == labelAdvice);
    final periods = [
      for (final i in s.items.sublist(future + 1, advice))
        if (i.tone != null && i.heading != null) i,
    ];
    final good = periods.where((p) => p.tone == PalapalaTone.good);
    final now = item(s, labelNowTransit);
    return ChatAnswer(
      [
        '${chatAreaLead.replaceAll('{area}', areaText[area.name]!.name)} ${item(s, labelSummary)}',
        ?now,
        if (good.isNotEmpty)
          chatNextGood.replaceAll('{when}', good.first.heading!)
        else if (periods.isNotEmpty)
          chatNextAny.replaceAll('{when}', periods.first.heading!)
        else
          s.items[future].text,
      ].join('\n\n'),
      more: group,
    );
  }

  switch (intent) {
    case ChatIntent.now:
      final dasha = byIntro(introDasha);
      final gochara = byIntro(introGochara);
      final parts = [
        if (dasha != null) ...[
          chatNowDasha.replaceAll('{dasha}', dasha.title.split(' — ').last),
          item(dasha, 'ඔබේ කේන්දරයට අනුව')!,
          for (final i in dasha.items)
            if (i.heading?.endsWith('අතුරු දශාව') ?? false) i.text,
        ],
        ?item(gochara, 'ශනිගේ බලපෑම'),
      ];
      if (parts.isEmpty) return const ChatAnswer(chatNowUnknown);
      return ChatAnswer('$chatNowLead\n\n${parts.join('\n\n')}', more: PalapalaGroup.general);
    case ChatIntent.me:
      final parts = [
        ?item(byIntro(introLagna), labelNature),
        ?item(byIntro(introNakath), labelNature),
      ];
      return ChatAnswer('$chatMeLead\n\n${parts.join('\n\n')}', more: PalapalaGroup.general);
    case ChatIntent.greeting:
      return const ChatAnswer(chatGreeting);
    case ChatIntent.help:
      return const ChatAnswer(chatHelp);
    default:
      return const ChatAnswer(chatUnknown);
  }
}
