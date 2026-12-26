/// "පවුලේ අද": everyone's stars for today on one card.
library;

import 'package:flutter/material.dart';

import '../data/day_watch.dart';
import '../data/profile.dart';
import '../data/relation.dart';
import '../engine/constants.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../i18n/lang.dart';
import '../palapala/daily.dart';
import '../share/share_card.dart';
import 'daily_cards.dart';
import 'home_screen.dart' show horoscopeOf;

class FamilyTodayCard extends StatelessWidget {
  const FamilyTodayCard({super.key, required this.people, required this.onOpenDay});
  final List<Profile> people;

  /// Opens the "අද" page for one person. Free: it is not the full chart.
  final ValueChanged<String> onOpenDay;

  static String _name(Profile p) {
    if (p.relation == Relation.self) return tr('මම', 'Me', 'நான்');
    return p.name.isEmpty ? (p.relation?.loc ?? p.dateText) : p.name;
  }

  /// Everyone's reading for [day]; people whose chart fails are left out.
  List<(Profile, DailyReading)> _readings(DateTime day) {
    final out = <(Profile, DailyReading)>[];
    try {
      final moon = currentPositions(SwephEphemeris(), DateTime.utc(day.year, day.month, day.day, 6, 30))[Graha.chandra]!;
      for (final p in people) {
        try {
          out.add((p, dailyPersonal(horoscopeOf(p), rashiOf(moon), nakathOf(moon), day: day)));
        } catch (_) {}
      }
    } catch (_) {}
    return out;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DayWatch.instance,
        builder: (context, _) {
          final day = DayWatch.instance.day;
          final list = _readings(day);
          if (list.isEmpty) return const SizedBox.shrink();
          final theme = Theme.of(context);
          final date = '${day.year} ${monthL[day.month - 1]} ${day.day}';
          final title = tr('පවුලේ අද', 'The family today', 'குடும்பம் இன்று');
          return Card(
            key: const Key('family_today'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                  Builder(
                    builder: (context) => IconButton(
                      key: const Key('share_family'),
                      tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
                      icon: const Icon(Icons.share, size: 20),
                      onPressed: () => shareCard(
                        context,
                        ShareCard(
                          kicker: date,
                          title: title,
                          body: tr('අද අපේ පවුලේ අයට දවස කොහොමද?', 'How is today for our family?', 'இன்று எங்கள் குடும்பத்துக்கு எப்படி?'),
                          lines: [
                            for (final (p, r) in list.take(8))
                              '${'★' * r.stars}${'☆' * (5 - r.stars)}  ${p.name.isEmpty ? _name(p) : p.name}',
                          ],
                        ),
                        fileName: 'family-today.png',
                        text: title,
                      ),
                    ),
                  ),
                ]),
                for (final (p, r) in list)
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    title: Text(_name(p), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: StarRow(r.stars),
                    onTap: () => onOpenDay(p.id),
                  ),
              ]),
            ),
          );
        },
      );
}
