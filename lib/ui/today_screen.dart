/// "අද" tab: the day's litha (panchanga), poya, "your day" for a saved
/// horoscope and the palapala of all 12 lagna.
library;

import 'package:flutter/material.dart';

import '../data/profile.dart';
import '../engine/constants.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../palapala/daily.dart';
import 'app_scope.dart';
import 'home_screen.dart';
import 'muhurta_screen.dart';
import 'theme.dart';
import '../i18n/lang.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, this.positionsAt, this.today, this.horoscopeFor});

  /// Defaults to Swiss Ephemeris.
  final PositionsAt? positionsAt;

  /// Defaults to the phone's date.
  final DateTime? today;

  /// Defaults to [horoscopeOf].
  final Horoscope Function(Profile)? horoscopeFor;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _day;
  String? _profileId;
  final _eph = SwephEphemeris();

  PositionsAt get _pos => widget.positionsAt ?? (t) => currentPositions(_eph, t);

  @override
  void initState() {
    super.initState();
    final t = widget.today ?? DateTime.now();
    _day = DateTime(t.year, t.month, t.day);
  }

  void _move(int days) => setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Panchanga p;
    try {
      p = panchanga(_day, _pos);
    } catch (e) {
      return Center(child: Text(tr('ලිත ගණනය කරන්න බැරි වුණා: $e', 'Could not calculate the almanac: $e', 'பஞ்சாங்கம் கணக்கிட முடியவில்லை: $e')));
    }
    final noon = _pos(DateTime.utc(_day.year, _day.month, _day.day, 6, 30));
    final moonRashi = rashiOf(noon[Graha.chandra]!);
    final moonNakath = nakathOf(noon[Graha.chandra]!);
    final profiles = AppScope.of(context).items;
    final profile = profiles.where((x) => x.id == _profileId).firstOrNull ?? profiles.firstOrNull;

    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
      Row(children: [
        IconButton(key: const Key('prev_day'), onPressed: () => _move(-1), icon: const Icon(Icons.chevron_left)),
        Expanded(
          child: Column(children: [
            Text('${_day.year} ${monthL[_day.month - 1]} ${_day.day}',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(weekdayL[_day.weekday], style: theme.textTheme.bodyMedium),
          ]),
        ),
        IconButton(key: const Key('next_day'), onPressed: () => _move(1), icon: const Icon(Icons.chevron_right)),
      ]),
      if (p.poya != null)
        Card(
          key: const Key('poya'),
          color: brandGold.withValues(alpha: 0.25),
          child: ListTile(
            leading: const Icon(Icons.brightness_1, color: brandGold),
            title: Text(p.poya!, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      _LithaCard(p: p),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const Key('open_muhurta'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => MuhurtaScreen(positionsAt: widget.positionsAt, horoscopeFor: widget.horoscopeFor),
        )),
        icon: const Icon(Icons.event_available),
        label: Text(tr('සුබ නැකත් සොයන්න (මංගල, නිවාස, වාහන ...)', 'Find auspicious times (wedding, house, vehicle ...)', 'சுப நேரம் தேடு (திருமணம், வீடு, வாகனம் ...)')),
      ),
      if (profile != null) ...[
        const SizedBox(height: 8),
        _PersonalCard(
          profile: profile,
          profiles: profiles,
          reading: dailyPersonal((widget.horoscopeFor ?? horoscopeOf)(profile), moonRashi, moonNakath),
          onPick: (id) => setState(() => _profileId = id),
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
        child: Text(tr('ලග්න පලාපල', 'Lagna forecasts', 'லக்ன பலன்கள்'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      Text(tr('චන්ද්‍රයා අද ${rashiL[moonRashi]} රාශියේ (${nakathL[moonNakath]} නැකත).', 'Today the Moon is in ${rashiL[moonRashi]} (${nakathL[moonNakath]} nakshatra).', 'இன்று சந்திரன் ${rashiL[moonRashi]} ராசியில் (${nakathL[moonNakath]} நட்சத்திரம்).'), style: theme.textTheme.bodySmall),
      for (final r in dailyAll(moonRashi)) _LagnaTile(r: r),
    ]);
  }
}

class _LithaCard extends StatelessWidget {
  const _LithaCard({required this.p});
  final Panchanga p;

  @override
  Widget build(BuildContext context) {
    String t(DateTime? utc) => utc == null ? '' : hm(p.place, utc);
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 110, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(child: Text(v)),
          ]),
        );
    final subha = p.horas.where((h) => h.subha).map((h) => '${t(h.span.start)}-${t(h.span.end)} (${h.lord.loc})');
    return Card(
      key: const Key('litha'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('ලිත (${p.place.name})', 'Almanac (Colombo)', 'பஞ்சாங்கம் (கொழும்பு)'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          row(tr('සූර්යෝදය', 'Sunrise', 'சூரிய உதயம்'), tr('${t(p.sunrise)}   ·   අස්තය ${t(p.sunset)}', '${t(p.sunrise)}   ·   sunset ${t(p.sunset)}', '${t(p.sunrise)}   ·   அஸ்தமனம் ${t(p.sunset)}')),
          row(tr('තිථිය', 'Tithi', 'திதி'), '${tithiName(p.tithi)}${p.tithiEnds != null ? tr('  (${t(p.tithiEnds)} දක්වා)', '  (until ${t(p.tithiEnds)})', '  (${t(p.tithiEnds)} வரை)') : ''}'),
          row(tr('නැකත', 'Nakshatra', 'நட்சத்திரம்'), '${nakathL[p.nakath]}${p.nakathEnds != null ? tr('  (${t(p.nakathEnds)} දක්වා)', '  (until ${t(p.nakathEnds)})', '  (${t(p.nakathEnds)} வரை)') : ''}'),
          row(tr('යෝගය', 'Yoga', 'யோகம்'), '${yogaSi[p.yoga]}${badYogas.contains(p.yoga) ? tr(' (අසුබ)', ' (inauspicious)', ' (அசுபம்)') : ''}'),
          row(tr('කරණය', 'Karana', 'கரணம்'), '${karanaSi(p.karana)}${isVishti(p.karana) ? tr(' (අසුබ)', ' (inauspicious)', ' (அசுபம்)') : ''}'),
          row(tr('රාහු කාලය', 'Rahu kalam', 'ராகு காலம்'), '${t(p.rahuKalaya.start)} - ${t(p.rahuKalaya.end)}'),
          row(tr('සුබ හෝරා', 'Good horas', 'சுப ஹோரைகள்'), subha.join('\n')),
          if (p.amavaka) row('', tr('අමාවක දවස: නව කටයුතු ආරම්භයට සුදුසු නැත.', 'New moon day: not good for starting new work.', 'அமாவாசை: புதிய காரியங்களைத் தொடங்க ஏற்றதல்ல.')),
        ]),
      ),
    );
  }
}

Widget _stars(int n) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++) Icon(i <= n ? Icons.star : Icons.star_border, color: brandGold, size: 16),
    ]);

class _PersonalCard extends StatelessWidget {
  const _PersonalCard({required this.profile, required this.profiles, required this.reading, required this.onPick});
  final Profile profile;
  final List<Profile> profiles;
  final DailyReading reading;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('personal_day'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: headerGradient(scheme), borderRadius: BorderRadius.circular(20)),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white, height: 1.5, fontFamily: 'NotoSansSinhala'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(tr('${profile.name} ගේ අද', '${profile.name}\'s day', '${profile.name} - இன்று'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            _stars(reading.stars),
            if (profiles.length > 1)
              PopupMenuButton<String>(
                icon: const Icon(Icons.swap_horiz, color: Colors.white),
                onSelected: onPick,
                itemBuilder: (_) => [for (final x in profiles) PopupMenuItem(value: x.id, child: Text(x.name))],
              ),
          ]),
          const SizedBox(height: 6),
          Text(reading.text),
          if (reading.taraText != null) Text(reading.taraText!, style: const TextStyle(color: brandGold)),
          const SizedBox(height: 4),
          Text(tr('සුබ වර්ණය: ${reading.colour}   ·   සුබ අංකය: ${reading.number}', 'Lucky number: ${reading.number}', 'அதிர்ஷ்ட எண்: ${reading.number}'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
        ]),
      ),
    );
  }
}

class _LagnaTile extends StatelessWidget {
  const _LagnaTile({required this.r});
  final DailyReading r;

  @override
  Widget build(BuildContext context) => Card(
        child: ExpansionTile(
          title: Text(tr('${rashiL[r.lagna]} ලග්නය', '${rashiL[r.lagna]} lagna', '${rashiL[r.lagna]} லக்னம்'), style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: _stars(r.stars),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.text, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 4),
            Text(tr('සුබ වර්ණය: ${r.colour}   ·   සුබ අංකය: ${r.number}', 'Lucky number: ${r.number}', 'அதிர்ஷ்ட எண்: ${r.number}'), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}
