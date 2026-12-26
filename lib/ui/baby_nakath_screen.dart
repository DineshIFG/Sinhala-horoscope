/// A new baby's nakath: ganda moola check, name letters and good times for
/// naming, first rice, first haircut and first letters. Downloadable PDF.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../engine/baby_nakath.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../palapala/name_letters.dart';
import '../palapala/remedies.dart';
import '../report/nakath_report.dart';
import 'extras_widgets.dart' show horoscopeKey;
import 'remedy_widgets.dart';
import 'remind_button.dart';
import 'theme.dart';
import '../i18n/lang.dart';
import 'art_banner.dart';

/// Unlock key for the baby nakath sheet of one horoscope.
String babyUnlockKey(Horoscope h) => 'baby:${horoscopeKey(h)}';

/// Charts of children under 6 get the baby nakath card.
bool isYoungChild(Horoscope h, {DateTime? today}) {
  final t = today ?? DateTime.now();
  final b = DateTime(h.input.year, h.input.month, h.input.day);
  return t.difference(b).inDays < 6 * 365;
}

/// Asks for the coins, then opens the screen.
Future<void> openBabyNakath(BuildContext context, Horoscope h, {PositionsAt? positionsAt, DateTime? today}) async {
  final ok = await ensureUnlocked(context,
      key: babyUnlockKey(h),
      cost: CoinRules.nakathPdfCost,
      what: tr('බබාගේ නැකත් පත්‍රය', 'Baby\'s nakath sheet', 'குழந்தையின் நல்ல நேரப் பட்டியல்'));
  if (!ok || !context.mounted) return;
  Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BabyNakathScreen(h: h, positionsAt: positionsAt, today: today)));
}

class BabyNakathScreen extends StatefulWidget {
  const BabyNakathScreen({super.key, required this.h, this.positionsAt, this.today});
  final Horoscope h;
  final PositionsAt? positionsAt;
  final DateTime? today;

  @override
  State<BabyNakathScreen> createState() => _BabyNakathScreenState();
}

class _BabyNakathScreenState extends State<BabyNakathScreen> {
  BabyNakathPlan? _plan;
  Object? _error;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 50), _make);
  }

  void _make() {
    final eph = SwephEphemeris();
    try {
      final p = babyNakath(widget.h, widget.today ?? DateTime.now(), widget.positionsAt ?? (t) => currentPositions(eph, t));
      if (mounted) setState(() => _plan = p);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _pdf() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      await shareBabyNakathPdf(_plan!);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(tr('PDF එක හදන්න බැරි වුණා: $e', 'Could not make the PDF: $e', 'PDF உருவாக்க முடியவில்லை: $e'))));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final theme = Theme.of(context);
    final name = widget.h.input.name;
    return Scaffold(
      appBar: AppBar(title: Text(tr('$name ගේ නැකත්', '$name\'s nakath', '$name - நல்ல நேரங்கள்'))),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      floatingActionButton: plan == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('baby_pdf'),
              onPressed: _sharing ? null : _pdf,
              icon: _sharing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.download),
              label: Text(tr('PDF download', 'Download PDF', 'PDF பதிவிறக்கம்')),
            ),
      body: _error != null
          ? Center(child: Text('$_error'))
          : plan == null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(tr('නැකත් හොයනවා...', 'Finding good times...', 'நல்ல நேரங்களைத் தேடுகிறது...')),
                  ]),
                )
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
                  const ArtBanner(AppArt.baby, key: Key('baby_banner'), height: 140, alignment: Alignment(0, -0.1)),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('උපන් නැකත', 'Birth nakshatra', 'ஜன்ம நட்சத்திரம்'), style: theme.textTheme.labelMedium),
                        Text('${nakathL[widget.h.janmaNakath]}  (${widget.h.janmaPada})',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                          plan.gandaMoola
                              ? tr('ගණ්ඩ මූල කාලයේ උපත. පහත පිළියම් කරන්න.', 'Born in ganda moola. See the remedies below.', 'கண்ட மூலத்தில் பிறப்பு. கீழே பரிகாரம் பாருங்கள்.')
                              : tr('ගණ්ඩ මූල දෝෂයක් නැහැ.', 'No ganda moola.', 'கண்ட மூல தோஷம் இல்லை.'),
                          key: const Key('ganda'),
                          style: TextStyle(color: plan.gandaMoola ? badColor(theme.colorScheme) : goodColor(theme.colorScheme)),
                        ),
                        if (plan.gandaMoola) const RemedyBox(remedy: gandaMoolaRemedy, initiallyExpanded: true),
                        const SizedBox(height: 10),
                        Text(tr('නමට ගැළපෙන මුල් අකුරු', 'Letters for the name', 'பெயருக்கான எழுத்துகள்'), style: theme.textTheme.labelMedium),
                        Text(nameLettersSi(nameLettersFor(widget.h)), style: const TextStyle(height: 1.5)),
                      ]),
                    ),
                  ),
                  for (final e in plan.events) _EventCard(e: e),
                  const SizedBox(height: 8),
                  Text(nakathNotice, style: theme.textTheme.bodySmall),
                ]),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.e});
  final BabyEvent e;

  @override
  Widget build(BuildContext context) {
    const place = LithaPlace();
    final theme = Theme.of(context);
    String ymd(DateTime d) => '${d.year} ${monthL[d.month - 1]} ${d.day}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(e.event.si, e.event.en, e.event.ta), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (e.past)
            Text(tr('මේ කාලය දැනටමත් පහු වෙලා.', 'This age has already passed.', 'இந்த வயது ஏற்கனவே கடந்துவிட்டது.'), style: theme.textTheme.bodySmall)
          else if (e.windows.isEmpty)
            Text(tr('ගැළපෙන නැකතක් හමු නොවුණා. ජ්‍යොතිෂවේදියෙකුගෙන් අහන්න.', 'No good time found. Ask an astrologer.', 'நல்ல நேரம் கிடைக்கவில்லை. ஜோதிடரிடம் கேளுங்கள்.'))
          else ...[
            Text(tr('${ymd(e.from)} සිට දින ${e.days}', '${e.days} days from ${ymd(e.from)}', '${ymd(e.from)} முதல் ${e.days} நாட்கள்'), style: theme.textTheme.bodySmall),
            for (final w in e.windows)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${ymd(w.day)} · ${weekdayL[w.day.weekday]} · ${hm(place, w.span.start)}-${hm(place, w.span.end)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  RemindButton(event: e.event, window: w),
                ]),
              ),
          ],
        ]),
      ),
    );
  }
}

/// Card on a young child's chart: opens the baby nakath sheet.
class BabyNakathCard extends StatelessWidget {
  const BabyNakathCard({super.key, required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('baby_card'),
      child: ListTile(
        leading: const Icon(Icons.child_care, color: brandGold, size: 32),
        title: Text(tr('බබාගේ නැකත් පත්‍රය', 'Baby\'s nakath sheet', 'குழந்தையின் நல்ல நேரப் பட்டியல்'), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(tr('නම තැබීම, බත් කැවීම, කෙස් කැපීම, අකුරු කියවීම සඳහා නැකත් + ගණ්ඩ මූල පරීක්ෂාව. PDF එකක් ලෙස download කරන්න.',
            'Good times for naming, first rice, first haircut and first letters, plus the ganda moola check. Download as a PDF.',
            'பெயர் சூட்டல், முதல் சோறு, முடி இறக்கல், அட்சராப்யாசம் நல்ல நேரங்கள் + கண்ட மூல சோதனை. PDF ஆக பதிவிறக்கவும்.')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openBabyNakath(context, h),
      ),
    );
  }
}
