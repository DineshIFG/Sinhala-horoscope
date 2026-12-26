/// Subha nakath finder screen.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../data/profile.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/muhurta.dart';
import '../engine/panchanga.dart';
import '../report/nakath_report.dart';
import 'app_scope.dart';
import 'baby_nakath_screen.dart';
import 'home_screen.dart';
import 'remind_button.dart';
import 'theme.dart';
import '../i18n/lang.dart';

class MuhurtaScreen extends StatefulWidget {
  const MuhurtaScreen({super.key, this.positionsAt, this.today, this.horoscopeFor});
  final PositionsAt? positionsAt;
  final DateTime? today;
  final Horoscope Function(Profile)? horoscopeFor;

  @override
  State<MuhurtaScreen> createState() => _MuhurtaScreenState();
}

class _MuhurtaScreenState extends State<MuhurtaScreen> {
  MuhurtaEvent _event = MuhurtaEvent.vivaha;
  int _days = 60;
  final Set<String> _people = {};
  List<MuhurtaWindow>? _results;
  List<Horoscope> _resultPeople = const [];
  DateTime? _resultFrom;
  String? _searchKey;
  bool _sharing = false;
  bool _busy = false;
  final _eph = SwephEphemeris();

  Future<void> _search(List<Profile> profiles) async {
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 50)); // let the spinner show
    final t = widget.today ?? DateTime.now();
    final from = DateTime(t.year, t.month, t.day + 1);
    final hf = widget.horoscopeFor ?? horoscopeOf;
    final people = [for (final p in profiles) if (_people.contains(p.id)) hf(p)];
    try {
      final r = findMuhurta(_event, from, _days, widget.positionsAt ?? (x) => currentPositions(_eph, x),
          people: people);
      setState(() {
        _results = r;
        _resultPeople = people;
        _resultFrom = from;
        _searchKey = 'muhurta:${_event.name}:${from.toIso8601String().substring(0, 10)}:$_days:'
            '${(_people.toList()..sort()).join(',')}';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pdf(List<MuhurtaWindow> r) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      await shareMuhurtaPdf(_event, r, _resultFrom!, _days, _resultPeople);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(tr('PDF එක හදන්න බැරි වුණා: $e', 'Could not make the PDF: $e', 'PDF உருவாக்க முடியவில்லை: $e'))));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profiles = AppScope.of(context).items;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('සුබ නැකත් සොයන්න', 'Find auspicious times', 'சுப நேரம் தேடு')), actions: const [CoinChip()]),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      body: ListenableBuilder(
        listenable: CoinWallet.instance,
        builder: (context, _) {
          final r = _results;
          final full = r != null && (!rewardSource.supported || CoinWallet.instance.isUnlocked(_searchKey!));
          final babies = [
            for (final p in profiles)
              if (isYoungChild((widget.horoscopeFor ?? horoscopeOf)(p), today: widget.today)) p,
          ];
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
            const SavedRemindersCard(),
            for (final b in babies)
              Card(
                child: ListTile(
                  key: Key('baby-${b.id}'),
                  leading: const Icon(Icons.child_care, color: brandGold),
                  title: Text(tr('${b.name} ගේ නැකත් පත්‍රය', '${b.name}\'s baby nakath sheet', '${b.name} - நல்ல நேரப் பட்டியல்')),
                  subtitle: Text(tr('නම, බත් කැවීම, කෙස් කැපීම, අකුරු', 'Naming, first rice, haircut, letters', 'பெயர், சோறு, முடி, எழுத்து')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openBabyNakath(context, (widget.horoscopeFor ?? horoscopeOf)(b),
                      positionsAt: widget.positionsAt, today: widget.today),
                ),
              ),
            DropdownButtonFormField<MuhurtaEvent>(
              key: const Key('muhurta_event'),
              initialValue: _event,
              decoration: InputDecoration(labelText: tr('කටයුත්ත', 'Event', 'நிகழ்வு')),
              items: [for (final e in MuhurtaEvent.values) DropdownMenuItem(value: e, child: Text(tr(e.si, e.en, e.ta)))],
              onChanged: (e) => setState(() {
                _event = e!;
                _results = null;
              }),
            ),
            const SizedBox(height: 12),
            Text(tr('කාලය', 'Period', 'காலம்'), style: theme.textTheme.labelLarge),
            Wrap(spacing: 8, children: [
              for (final d in [30, 60, 90])
                ChoiceChip(
                  label: Text(tr('ඊළඟ දින $d', 'Next $d days', 'அடுத்த $d நாட்கள்')),
                  selected: _days == d,
                  onSelected: (_) => setState(() {
                    _days = d;
                    _results = null;
                  }),
                ),
            ]),
            if (profiles.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(tr('කාටද? (එයාගේ උපන් නැකතට ගැළපෙන දවස් විතරක් පෙන්වනවා)', 'For whom? (shows only days that suit their birth star)', 'யாருக்கு? (அவர்களின் நட்சத்திரத்துக்கு ஏற்ற நாட்கள் மட்டும்)'), style: theme.textTheme.labelLarge),
              Wrap(spacing: 8, children: [
                for (final p in profiles)
                  FilterChip(
                    label: Text(p.name),
                    selected: _people.contains(p.id),
                    onSelected: (v) => setState(() {
                      v ? _people.add(p.id) : _people.remove(p.id);
                      _results = null;
                    }),
                  ),
              ]),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('muhurta_search'),
              onPressed: _busy ? null : () => _search(profiles),
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
              label: Text(tr('සොයන්න', 'Search', 'தேடு')),
            ),
            const SizedBox(height: 16),
            if (r != null && r.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(tr('මේ කාලයේ ගැළපෙන නැකතක් හමු වුණේ නැහැ. කාලය වැඩි කරලා බලන්න.', 'No suitable time found in this period. Try a longer period.', 'இந்தக் காலத்தில் பொருத்தமான நேரம் இல்லை. நீண்ட காலத்தைத் தேர்ந்தெடுக்கவும்.')),
                ),
              ),
            if (r != null && r.isNotEmpty) ...[
              Text(tr('හොඳම නැකත් ${r.length} ක් හමු වුණා', 'Found ${r.length} good times', '${r.length} நல்ல நேரங்கள் கிடைத்தன'), style: theme.textTheme.titleMedium),
              _WindowCard(w: r.first, event: _event),
              if (full)
                for (final (i, w) in r.skip(1).indexed) ...[
                  _WindowCard(w: w, event: _event),
                  // One list ad after the 5th time, only in a long list.
                  if (i == 3 && r.length > 6) const AdNativeCard(key: Key('muhurta_native')),
                ]
              else if (r.length > 1)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      const Icon(Icons.lock_outline, color: brandGold, size: 32),
                      const SizedBox(height: 8),
                      Text(tr('ඉතිරි නැකත් ${r.length - 1} බලන්න.', 'See the other ${r.length - 1} times.', 'மீதமுள்ள ${r.length - 1} நேரங்களைப் பாருங்கள்.'), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const Key('unlock_muhurta'),
                        onPressed: () => ensureUnlocked(context,
                            key: _searchKey!, cost: CoinRules.muhurtaCost, what: tr('සුබ නැකත් ලැයිස්තුව', 'List of auspicious times', 'சுப நேரப் பட்டியல்')),
                        icon: const Icon(Icons.lock_open),
                        label: Text(unlockLabel(CoinRules.muhurtaCost)),
                      ),
                    ]),
                  ),
                ),
              if (full) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('muhurta_pdf'),
                  onPressed: _sharing ? null : () => _pdf(r),
                  icon: const Icon(Icons.download),
                  label: Text(tr('මේ නැකත් PDF එකක් ලෙස download කරන්න', 'Download these times as a PDF', 'இந்த நேரங்களை PDF ஆக பதிவிறக்கவும்')),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                tr('මේවා ලිතේ දළ සුබ කාල පමණි. ලග්නය සහිත නිවැරදි නැකත ජ්‍යෝතිෂවේදියෙකුගෙන් ගන්න.', 'These are only rough good times from the almanac. Get the exact time with the lagna from an astrologer.', 'இவை பஞ்சாங்கத்திலிருந்து தோராயமான நல்ல நேரங்கள் மட்டுமே. லக்னத்துடன் சரியான நேரத்தை ஜோதிடரிடம் பெறுங்கள்.'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ]);
        },
      ),
    );
  }
}

class _WindowCard extends StatelessWidget {
  const _WindowCard({required this.w, required this.event});
  final MuhurtaEvent event;
  final MuhurtaWindow w;

  @override
  Widget build(BuildContext context) {
    const place = LithaPlace();
    return Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [ListTile(
        leading: CircleAvatar(
          backgroundColor: brandGold.withValues(alpha: 0.25),
          child: Text('${w.day.day}', style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        title: Text('${w.day.year} ${monthL[w.day.month - 1]} ${w.day.day}  ·  ${weekdayL[w.day.weekday]}'),
        subtitle: Text('${hm(place, w.span.start)} - ${hm(place, w.span.end)}\n${w.reasons.join('  ·  ')}',
            style: const TextStyle(height: 1.5)),
        isThreeLine: true,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < w.score.clamp(1, 6) - 2; i++) const Icon(Icons.star, color: brandGold, size: 14),
        ]),
      ),
      RemindButton(event: event, window: w),
      ]),
    );
  }
}
