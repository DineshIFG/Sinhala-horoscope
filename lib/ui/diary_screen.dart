/// The day diary: the evening question on the "අද" page and the month view.
library;

import 'package:flutter/material.dart';

import '../data/day_watch.dart';
import '../data/diary.dart';
import '../i18n/lang.dart';
import 'theme.dart';

/// Hour from which the day can be looked back on.
const int diaryFromHour = 17;

void openDiary(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DiaryScreen()));

/// "අද දවස කොහොමද ගියේ?" with three faces. Shown from [diaryFromHour].
class DiaryCard extends StatelessWidget {
  const DiaryCard({super.key, required this.day, required this.stars, this.hour});
  final DateTime day;
  final int stars;

  /// Defaults to the phone's clock.
  final int? hour;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Diary.instance,
        builder: (context, _) {
          final diary = Diary.instance;
          if (!diary.loaded || (hour ?? DateTime.now().hour) < diaryFromHour) return const SizedBox.shrink();
          final now = diary[day];
          final theme = Theme.of(context);
          return Card(
            key: const Key('diary_card'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Column(children: [
                Text(tr('අද දවස කොහොමද ගියේ?', 'How did today go?', 'இன்றைய நாள் எப்படிப் போனது?'),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 4, children: [
                  for (final m in DayMood.values.reversed)
                    ChoiceChip(
                      key: Key('mood_${m.name}'),
                      showCheckmark: false,
                      label: Text('${m.face} ${m.loc}'),
                      selected: now?.mood == m,
                      onSelected: (_) => diary.mark(day, m, stars),
                    ),
                ]),
                TextButton(
                  onPressed: () => openDiary(context),
                  child: Text(tr('මගේ දින පොත බලන්න', 'See my day diary', 'என் நாட்குறிப்பைப் பார்')),
                ),
              ]),
            ),
          );
        },
      );
}

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, this.today});

  /// Defaults to the phone's date.
  final DateTime? today;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  late final DateTime _today = widget.today ?? DayWatch.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);

  void _move(int n) => setState(() => _month = DateTime(_month.year, _month.month + n));

  static Color _colour(DayMood m) => switch (m) {
        DayMood.good => const Color(0xFF2E7D32),
        DayMood.okay => const Color(0xFFB7791F),
        DayMood.hard => const Color(0xFFC62828),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = _month.weekday - 1; // Monday first
    final last = !_month.isBefore(DateTime(_today.year, _today.month));
    return Scaffold(
      appBar: AppBar(title: Text(tr('මගේ දින පොත', 'My day diary', 'என் நாட்குறிப்பு'))),
      body: ListenableBuilder(
        listenable: Diary.instance,
        builder: (context, _) {
          final diary = Diary.instance;
          final (marked, matched) = diary.month(_month.year, _month.month);
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
            Row(children: [
              IconButton(key: const Key('diary_prev'), onPressed: () => _move(-1), icon: const Icon(Icons.chevron_left)),
              Expanded(
                child: Text('${_month.year} ${monthL[_month.month - 1]}',
                    textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              IconButton(key: const Key('diary_next'), onPressed: last ? null : () => _move(1), icon: const Icon(Icons.chevron_right)),
            ]),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.8,
              children: [
                for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                for (var d = 1; d <= days; d++) _cell(diary[DateTime(_month.year, _month.month, d)], d, theme),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  marked == 0
                      ? tr('මේ මාසේ තවම දවසක් ලකුණු කරලා නැහැ. හැමදාම හවස 5 න් පස්සේ "අද" පිටුවේ අද දවස ගියේ කොහොමද කියලා ලකුණු කරන්න.',
                          'No days marked this month yet. After 5 pm, mark how your day went on the "Today" page.',
                          'இந்த மாதம் இன்னும் எந்த நாளும் குறிக்கப்படவில்லை. மாலை 5 மணிக்குப் பிறகு "இன்று" பக்கத்தில் குறியுங்கள்.')
                      : tr('දවස් $marked ක් ලකුණු කළා. ඒකෙන් දවස් $matched ක් පලාපල එක්ක ගැළපුණා.',
                          'You marked $marked days. $matched of them matched the forecast.',
                          '$marked நாட்கள் குறித்தீர்கள். அதில் $matched நாட்கள் பலனுடன் பொருந்தின.'),
                  key: const Key('diary_summary'),
                  style: const TextStyle(height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(tr('මේක ඔයාගේ phone එකේ විතරයි තියෙන්නේ.', 'This stays only on your phone.', 'இது உங்கள் தொலைபேசியில் மட்டுமே இருக்கும்.'),
                style: theme.textTheme.bodySmall),
          ]);
        },
      ),
    );
  }

  Widget _cell(DiaryEntry? e, int d, ThemeData theme) {
    final c = e == null ? theme.colorScheme.outlineVariant : _colour(e.mood);
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: e == null ? null : c.withValues(alpha: 0.15),
        border: Border.all(color: c),
        borderRadius: BorderRadius.circular(8),
      ),
      child: FittedBox(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$d', style: const TextStyle(fontSize: 12)),
          Text(e?.mood.face ?? ' ', style: const TextStyle(fontSize: 16)),
          Text(e == null ? ' ' : '★${e.stars}', style: const TextStyle(fontSize: 10, color: brandGold)),
        ]),
      ),
    );
  }
}
