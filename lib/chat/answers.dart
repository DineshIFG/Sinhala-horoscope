import '../i18n/lang.dart';
import '../palapala/areas_si.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import 'answers_l10n.dart';
import 'answers_si.dart';
import 'chat_day.dart';
import 'intents.dart';

/// English and Tamil: the palapala is Sinhala only, so a short answer from
/// the same stars, periods, lagna and dasha.
ChatAnswer _shortAnswer(ChatIntent? intent, List<PalapalaSection> sections, ChatDay? day) {
  final area = intent?.area;
  if (area != null) {
    final group = PalapalaGroup.of(area);
    final s = sections.firstWhere((s) => s.group == group && s.stars != null);
    final future = s.items.indexWhere((i) => i.heading == labelFuture);
    final periods = [
      for (final i in s.items.skip(future + 1))
        if (i.tone != null && i.heading != null && i.heading!.contains('සිට')) i,
    ];
    final good = periods.where((p) => p.tone == PalapalaTone.good).firstOrNull;
    final next = good ?? periods.firstOrNull;
    return ChatAnswer([
      areaAnswer(area, s.stars!),
      if (next != null) nextPeriodAnswer(next.heading!, good: good != null),
    ].join('\n\n'), more: group);
  }
  final h = day?.h;
  switch (intent) {
    case ChatIntent.now when h != null:
      final maha = h.mahaAt(DateTime.now().toUtc());
      return maha == null ? ChatAnswer(chatUnknownL) : ChatAnswer(periodAnswer(maha.graha), more: PalapalaGroup.general);
    case ChatIntent.me when h != null:
      return ChatAnswer(natureAnswer(h.firstHouseRashi), more: PalapalaGroup.general);
    case ChatIntent.greeting:
      return ChatAnswer(chatGreetingL);
    case ChatIntent.help:
      return ChatAnswer(chatHelpL);
    default:
      return ChatAnswer(chatUnknownL);
  }
}

/// One bot reply. [more] is the palapala group to open for the full reading.
class ChatAnswer {
  const ChatAnswer(this.text, {this.more});
  final String text;
  final PalapalaGroup? more;
}

/// Answers [intent] (null = not understood) from the palapala already built
/// for this chart, so the chat never disagrees with the පලාපල tab.
///
/// [day] answers the questions about today, tomorrow, Rahu kalaya and good
/// days; it also gives the English and Tamil answers their chart.
ChatAnswer answerFor(ChatIntent? intent, List<PalapalaSection> sections, {ChatDay? day}) {
  if (intent != null && intent.daily) {
    if (day == null) return ChatAnswer(chatNoDayL);
    try {
      return ChatAnswer(switch (intent) {
        ChatIntent.tomorrow => day.day(1),
        ChatIntent.rahu => day.rahu(),
        ChatIntent.goodDay => day.goodDays(),
        _ => day.day(0),
      });
    } catch (_) {
      return ChatAnswer(chatNoDayL);
    }
  }
  if (lang != Lang.si) return _shortAnswer(intent, sections, day);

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
