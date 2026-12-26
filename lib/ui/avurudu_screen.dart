/// Avurudu nekath: the official times for the Sinhala and Tamil New Year,
/// a countdown to the dawn, and a share card for WhatsApp.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../data/avurudu.dart';
import '../i18n/lang.dart';
import '../share/share_card.dart';
import 'theme.dart';
import 'art_banner.dart';

String _two(int n) => n.toString().padLeft(2, '0');
String avuruduTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';
String avuruduDate(DateTime d) => '${monthL[d.month - 1]} ${d.day} · ${weekdayL[d.weekday]}';

/// "තව දවස් 109 යි", counted in calendar days.
String avuruduLeft(DateTime dawn, DateTime today) {
  final n = DateTime.utc(dawn.year, dawn.month, dawn.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  if (n > 0) return tr('අවුරුද්දට තව දවස් $n යි', '$n days to the New Year', 'புத்தாண்டுக்கு இன்னும் $n நாட்கள்');
  if (n == 0) return tr('අද අලුත් අවුරුද්ද!', 'The New Year is today!', 'இன்று புத்தாண்டு!');
  return tr('සුබ අලුත් අවුරුද්දක් වේවා!', 'Happy New Year!', 'இனிய புத்தாண்டு நல்வாழ்த்துகள்!');
}

/// One line per item, for the share card and the share text.
String avuruduLine(AvuruduItem i) {
  final when = i.at == null
      ? avuruduDate(i.day)
      : '${monthL[i.day.month - 1]} ${i.day.day} ${avuruduTime(i.at!)}${i.until == null ? '' : '-${avuruduTime(i.until!)}'}';
  return '${i.title}: $when';
}

class AvuruduScreen extends StatelessWidget {
  const AvuruduScreen({super.key, required this.year, this.now});
  final AvuruduYear year;

  /// Defaults to the phone's time.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final t = now ?? DateTime.now();
    final left = year.dawn.difference(t);
    final title = tr('${year.year} අලුත් අවුරුදු නැකත්', '${year.year} New Year nekath', '${year.year} புத்தாண்டு சுப நேரங்கள்');

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: [
        IconButton(
          key: const Key('share_avurudu'),
          tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
          icon: const Icon(Icons.share),
          onPressed: () => shareCard(
            context,
            ShareCard(
              kicker: tr('සිංහල හා හින්දු අලුත් අවුරුද්ද', 'Sinhala and Tamil New Year', 'சிங்கள தமிழ் புத்தாண்டு'),
              title: title,
              body: tr('අලුත් අවුරුද්ද උදාව: අප්‍රේල් ${year.dawn.day} ${avuruduTime(year.dawn)}', 'The New Year dawns: April ${year.dawn.day}, ${avuruduTime(year.dawn)}',
                  'புத்தாண்டு பிறப்பு: ஏப்ரல் ${year.dawn.day}, ${avuruduTime(year.dawn)}'),
              lines: [for (final i in year.items) if (i.key != 'dawn' && i.at != null) avuruduLine(i)],
            ),
            fileName: 'avurudu-nekath-${year.year}.png',
            text: title,
          ),
        ),
      ]),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        const ArtBanner(AppArt.avurudu, key: Key('avurudu_banner'), height: 150),
        const SizedBox(height: 12),
        Container(
          key: const Key('avurudu_countdown'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: headerGradient(scheme), borderRadius: BorderRadius.circular(20)),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white, fontFamily: 'NotoSansSinhala', height: 1.5),
            child: Column(children: [
              Text(tr('අලුත් අවුරුද්ද උදාවෙන්නේ', 'The New Year dawns on', 'புத்தாண்டு பிறக்கும் நேரம்')),
              Text('${avuruduDate(year.dawn)}  ${avuruduTime(year.dawn)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                left.isNegative
                    ? tr('සුබ අලුත් අවුරුද්දක් වේවා!', 'Happy New Year!', 'இனிய புத்தாண்டு நல்வாழ்த்துகள்!')
                    : left.inDays > 0
                        ? tr('තව දවස් ${left.inDays} යි', '${left.inDays} days to go', 'இன்னும் ${left.inDays} நாட்கள்')
                        : tr('තව පැය ${left.inHours} යි', '${left.inHours} hours to go', 'இன்னும் ${left.inHours} மணி நேரம்'),
                style: const TextStyle(color: brandGold, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        for (final i in year.items) _ItemCard(i),
        const SizedBox(height: 8),
        Text(tr('වෙලාවන් ශ්‍රී ලංකා වේලාවෙන්, මුළු රටටම එකයි. මූලාශ්‍රය: ${year.source}.', 'Times are Sri Lanka time, the same for the whole island. Source: ${year.source}.',
                'நேரங்கள் இலங்கை நேரம், நாடு முழுவதும் ஒன்றே. மூலம்: ${year.source}.'),
            style: theme.textTheme.bodySmall),
      ]),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.i);
  final AvuruduItem i;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: Key('avurudu_${i.key}'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(i.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
            // No card for an item whose time is still unknown.
            if (i.at != null)
              Builder(
                builder: (context) => IconButton(
                  key: Key('share_avurudu_${i.key}'),
                  visualDensity: VisualDensity.compact,
                  tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
                  icon: const Icon(Icons.share, size: 18),
                  onPressed: () => shareCard(
                    context,
                    ShareCard(
                      kicker: tr('අලුත් අවුරුදු නැකත්', 'New Year nekath', 'புத்தாண்டு சுப நேரங்கள்'),
                      title: i.title,
                      body: '${avuruduDate(i.day)}\n${avuruduTime(i.at!)}${i.until == null ? '' : ' - ${avuruduTime(i.until!)}'}',
                      lines: [
                        if (i.colour != null) tr('වර්ණය: ${i.colour}', 'Colour: ${i.colour}', 'நிறம்: ${i.colour}'),
                        if (i.direction != null) tr('දිශාව: ${i.direction}', 'Face: ${i.direction}', 'திசை: ${i.direction}'),
                        if (i.steps != null) i.steps!,
                      ],
                    ),
                    fileName: 'avurudu-${i.key}.png',
                    text: i.title,
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 2),
          Text(avuruduDate(i.day), style: theme.textTheme.bodySmall),
          if (i.at != null)
            Text(i.until == null ? avuruduTime(i.at!) : '${avuruduTime(i.at!)} - ${avuruduTime(i.until!)}',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700))
          else if (i.key == 'hearth' || i.key == 'work')
            Text(tr('වෙලාව නිල නැකත් පත්‍රයෙන් තහවුරු කරලා ඉක්මනින් දානවා.', 'The time will be added once checked against the official sheet.', 'அதிகாரப்பூர்வ நேரம் உறுதி செய்த பின் சேர்க்கப்படும்.'),
                style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          if (i.colour != null || i.direction != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(spacing: 8, children: [
                if (i.colour != null) Chip(avatar: const Icon(Icons.checkroom, size: 16), label: Text(tr('වර්ණය: ${i.colour}', 'Colour: ${i.colour}', 'நிறம்: ${i.colour}')), visualDensity: VisualDensity.compact),
                if (i.direction != null) Chip(avatar: const Icon(Icons.explore_outlined, size: 16), label: Text(tr('දිශාව: ${i.direction}', 'Face: ${i.direction}', 'திசை: ${i.direction}')), visualDensity: VisualDensity.compact),
              ]),
            ),
          if (i.steps != null) ...[
            const SizedBox(height: 6),
            Text(i.steps!, style: const TextStyle(height: 1.5)),
          ],
        ]),
      ),
    );
  }
}
