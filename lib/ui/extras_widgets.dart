/// Coin-unlocked extras on the result screen: the "next 12 months" tab and
/// the baby name letters card.
library;

import 'package:flutter/material.dart';

import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../palapala/apala.dart';
import '../palapala/name_letters.dart';
import '../palapala/remedies.dart';
import '../palapala/year_ahead.dart';
import 'remedy_widgets.dart';
import 'theme.dart';
import '../i18n/lang.dart';
import '../i18n/plain.dart';

/// Same birth details give the same key, so an unlock stays with the person.
String horoscopeKey(Horoscope h) {
  final i = h.input;
  return '${i.name}|${i.year}-${i.month}-${i.day}|${i.timeKnown ? '${i.hour}:${i.minute}' : 'x'}|${i.placeName}';
}

bool _isUnlocked(String key) => !rewardSource.supported || CoinWallet.instance.isUnlocked(key);

class _LockCard extends StatelessWidget {
  const _LockCard({required this.buttonKey, required this.text, required this.cost, required this.onUnlock});
  final Key buttonKey;
  final String text;
  final int cost;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Icon(Icons.lock_outline, color: brandGold, size: 32),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: buttonKey,
              onPressed: onUnlock,
              icon: const Icon(Icons.lock_open),
              label: Text(tr('කාසි $cost න් බලන්න', 'See it for $cost coins', '$cost நாணயங்களில் பார்க்கவும்')),
            ),
          ]),
        ),
      );
}

// ------------------------------------------------------------ year ahead

class YearAheadTab extends StatefulWidget {
  const YearAheadTab({super.key, required this.h, this.positionsAt, this.from});
  final Horoscope h;

  /// Defaults to Swiss Ephemeris.
  final PositionsAt? positionsAt;

  /// Defaults to now.
  final DateTime? from;

  @override
  State<YearAheadTab> createState() => _YearAheadTabState();
}

class _YearAheadTabState extends State<YearAheadTab> {
  YearAhead? _year;
  List<ApalaPeriod> _apala = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    try {
      final eph = SwephEphemeris();
      final from = widget.from ?? DateTime.now().toUtc();
      final pos = widget.positionsAt ?? (t) => currentPositions(eph, t);
      _year = yearAhead(widget.h, from, pos);
      _apala = apalaPeriods(widget.h, from, pos);
    } catch (e) {
      _error = '$e';
    }
  }

  @override
  Widget build(BuildContext context) {
    final y = _year;
    if (y == null) {
      return Center(child: Text(tr('ගණනය කරන්න බැරි වුණා: $_error', 'Could not calculate: $_error', 'கணக்கிட முடியவில்லை: $_error')));
    }
    final key = 'year:${horoscopeKey(widget.h)}';
    return ListenableBuilder(
      listenable: CoinWallet.instance,
      builder: (context, _) {
        final full = _isUnlocked(key);
        final small = Theme.of(context).textTheme.bodySmall;
        return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
          _ApalaCard(periods: _apala, now: widget.from ?? DateTime.now().toUtc()),
          const SizedBox(height: 8),
          Text(tr('ඊළඟ මාස 12 (ග්‍රහයන් දැන් අහසේ ගමන් කරන තැන් හා ඔයාගේ දශාව අනුව)', 'Next 12 months (from the transits of Saturn, Jupiter, Rahu, Mars, Sun and the dasha)', 'அடுத்த 12 மாதங்கள் (சனி, குரு, ராகு, செவ்வாய், சூரியன் கோசாரம் மற்றும் தசை அடிப்படையில்)'), style: small),
          const SizedBox(height: 8),
          _MonthCard(month: y.months.first),
          if (full) ...[
            for (final m in y.months.skip(1)) _MonthCard(month: m),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Text(tr('ග්‍රහ මාරු', 'Planet sign changes', 'கிரகப் பெயர்ச்சிகள்'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (y.changes.isEmpty)
              Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(tr('මේ වසරේ ශනි, ගුරු, රාහු රාශි මාරු නැත.', 'No sign changes of Saturn, Jupiter or Rahu this year.', 'இந்த ஆண்டு சனி, குரு, ராகு பெயர்ச்சி இல்லை.')))),
            for (final c in y.changes)
              Card(
                child: ListTile(
                  leading: Icon(c.good ? Icons.trending_up : Icons.warning_amber,
                      color: c.good ? goodColor(Theme.of(context).colorScheme) : averageColor(Theme.of(context).colorScheme)),
                  title: Text('${c.date.year} ${monthL[c.date.month - 1]} ${c.date.day}'),
                  subtitle: Text(c.si, style: const TextStyle(height: 1.5)),
                ),
              ),
          ] else
            _LockCard(
              buttonKey: const Key('unlock_year'),
              text: tr('ඉතිරි මාස 11 පලාපල සහ ශනි, ගුරු, රාහු මාරු වෙන දින බලන්න.', 'See the other 11 months and the dates Saturn, Jupiter and Rahu change sign.', 'மீதமுள்ள 11 மாதங்களையும் சனி, குரு, ராகு பெயர்ச்சி தேதிகளையும் பாருங்கள்.'),
              cost: CoinRules.yearAheadCost,
              onUnlock: () => ensureUnlocked(context,
                  key: key, cost: CoinRules.yearAheadCost, what: tr('ඊළඟ මාස 12 පලාපල', 'Next 12 months forecast', 'அடுத்த 12 மாத பலன்கள்')),
            ),
          const SizedBox(height: 8),
          Text(tr('මෙය පොදු ජ්‍යොතිෂ නීති අනුව කළ පරිගණක ගණනයකි.', 'This is a computer calculation using common transit rules.', 'இது பொதுவான கோசார விதிகளின்படி கணினி கணக்கீடு.'), style: small),
        ]);
      },
    );
  }
}

String _ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Apala kalaya for the next 3 years (free).
class _ApalaCard extends StatelessWidget {
  const _ApalaCard({required this.periods, required this.now});
  final List<ApalaPeriod> periods;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = periods.where((p) => p.activeAt(now)).toList();
    final later = periods.where((p) => p.start.isAfter(now)).toList();
    Widget tile(ApalaPeriod p) => ExpansionTile(
          leading: Icon(Icons.warning_amber, color: p.strong ? badColor(scheme) : averageColor(scheme)),
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${p.activeAt(now) ? tr('දැනට', 'Now', 'தற்போது') : _ymd(p.start)}  →  ${_ymd(p.end)}'),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.advice, style: const TextStyle(height: 1.5)),
            if (p.graha != null) RemedyBox(remedy: grahaRemedy(p.graha!)),
          ],
        );
    return Card(
      key: const Key('apala'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: TermLabel(tr('අපල කාල (ඊළඟ අවුරුදු 3)', 'Difficult periods (next 3 years)', 'கஷ்ட காலங்கள் (அடுத்த 3 ஆண்டுகள்)'), 'apala',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          if (active.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(tr('දැනට විශේෂ අපලයක් නැත.', 'No special difficult period right now.', 'தற்போது சிறப்பு கஷ்ட காலம் இல்லை.')),
            ),
          for (final p in active) tile(p),
          if (later.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(tr('ඉදිරියට', 'Coming up', 'வரவிருப்பவை'), style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          for (final p in later) tile(p),
        ]),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.month});
  final MonthForecast month;

  @override
  Widget build(BuildContext context) {
    final m = month;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('${m.start.year} ${monthL[m.start.month - 1]}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            for (var i = 1; i <= 5; i++)
              Icon(i <= m.stars ? Icons.star : Icons.star_border, color: brandGold, size: 18),
          ]),
          if (m.maha != null)
            Text(tr('${m.maha!.loc} මහ දශාව${m.antara != null ? ' / ${m.antara!.loc} අන්තර්' : ''}', '${m.maha!.loc} maha dasha${m.antara != null ? ' / ${m.antara!.loc} antara' : ''}', '${m.maha!.loc} மகா தசை${m.antara != null ? ' / ${m.antara!.loc} புக்தி' : ''}'),
                style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          for (final n in m.notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('•  $n', style: const TextStyle(height: 1.5)),
            ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------ name letters

class NameLettersCard extends StatelessWidget {
  const NameLettersCard({super.key, required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final key = 'names:${horoscopeKey(h)}';
    final n = nameLettersFor(h);
    return ListenableBuilder(
      listenable: CoinWallet.instance,
      builder: (context, _) {
        if (!_isUnlocked(key)) {
          return _LockCard(
            buttonKey: const Key('unlock_names'),
            text: tr('බබාට නම තියන්න ගැළපෙන මුල් අකුරු (නැකත හා පාදය අනුව).', 'First letters that suit a baby\'s name (by nakshatra and pada).', 'குழந்தையின் பெயருக்கு ஏற்ற முதல் எழுத்துகள் (நட்சத்திரம், பாதம் அடிப்படையில்).'),
            cost: CoinRules.nameLettersCost,
            onUnlock: () => ensureUnlocked(context,
                key: key, cost: CoinRules.nameLettersCost, what: tr('බබාට නම් අකුරු', 'Baby name letters', 'குழந்தை பெயர் எழுத்துகள்')),
          );
        }
        return Card(
          key: const Key('name_letters'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('නම් අකුරු', 'Name letters', 'பெயர் எழுத்துகள்'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Center(
                child: Text(n.main,
                    style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: brandGold)),
              ),
              Text(nameLettersSi(n), style: const TextStyle(height: 1.5)),
            ]),
          ),
        );
      },
    );
  }
}
