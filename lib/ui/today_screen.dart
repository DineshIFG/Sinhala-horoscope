/// "අද" tab: the day's litha (panchanga), poya, "your day" for a saved
/// horoscope and the palapala of all 12 lagna.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../data/avurudu.dart';
import '../data/day_watch.dart';
import '../data/profile.dart';
import '../engine/constants.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../palapala/daily.dart';
import '../palapala/lucky.dart';
import 'app_scope.dart';
import 'avurudu_screen.dart';
import 'daily_cards.dart';
import 'diary_screen.dart';
import 'palm_screen.dart' show PalmLessonCard;
import 'home_screen.dart';
import 'start_guide.dart';
import '../data/relation.dart';
import 'muhurta_screen.dart';
import 'theme.dart';
import '../i18n/lang.dart';
import '../i18n/plain.dart';
import '../palapala/period.dart';
import '../palapala/remedies.dart';
import '../share/share_card.dart';
import 'art_banner.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, this.positionsAt, this.today, this.horoscopeFor, this.profileId, this.dayOffset = 0});

  /// Whose day to show first (default: "me").
  final String? profileId;

  /// 1 opens tomorrow.
  final int dayOffset;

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
  /// The date shown, and the real today.
  late DateTime _day, _today;
  late String? _profileId = widget.profileId;
  final _eph = SwephEphemeris();

  PositionsAt get _pos => widget.positionsAt ?? (t) => currentPositions(_eph, t);

  @override
  void initState() {
    super.initState();
    final t = widget.today ?? DateTime.now();
    _today = DateTime(t.year, t.month, t.day);
    _day = DateTime(t.year, t.month, t.day + widget.dayOffset);
    if (widget.today == null) DayWatch.instance.addListener(_dayChanged);
  }

  @override
  void dispose() {
    DayWatch.instance.removeListener(_dayChanged);
    super.dispose();
  }

  /// A new day began (or the app came back): follow it, unless the user is
  /// looking at another date.
  void _dayChanged() {
    if (!mounted) return;
    setState(() {
      final now = DayWatch.instance.day;
      if (_day == _today) _day = now;
      _today = now;
    });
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
    final lucky = LuckyDay(_day, _pos);
    final dayLabel = '${_day.year} ${monthL[_day.month - 1]} ${_day.day}';
    final moonRashi = rashiOf(noon[Graha.chandra]!);
    final moonNakath = nakathOf(noon[Graha.chandra]!);
    final profiles = AppScope.of(context).items;
    final isToday = _day == _today;
    final profile = profiles.where((x) => x.id == _profileId).firstOrNull ?? myProfile(profiles) ?? profiles.firstOrNull;
    final reading = profile == null
        ? null
        : dailyPersonal((widget.horoscopeFor ?? horoscopeOf)(profile), moonRashi, moonNakath, day: _day, lucky: lucky);

    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
      const ArtBanner(AppArt.todayBanner, key: Key('today_banner'), height: 110),
      const SizedBox(height: 8),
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
      if (profile == null || reading == null)
        const _NoChartCard()
      else ...[
        const SizedBox(height: 8),
        _PersonalCard(
          profile: profile,
          profiles: profiles,
          reading: reading,
          dayLabel: dayLabel,
          isToday: isToday,
          onPick: (id) => setState(() => _profileId = id),
        ),
        DayAreasCard(key: const Key('day_areas'), areas: reading.areas),
      ],
      if (isToday && reading != null && profile?.id == (myProfile(profiles) ?? profiles.first).id)
        DiaryCard(day: _day, stars: reading.stars),
      if (isToday) const DailyGiftCard(),
      if (isToday && profile != null) const DailyPromptCard(),
      const SizedBox(height: 8),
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
      // One list ad between the day's cards.
      const AdNativeCard(key: Key('today_native')),
      if (currentAvurudu(_day) case final av?)
        Card(
          key: const Key('open_avurudu'),
          color: brandGold.withValues(alpha: 0.18),
          child: ListTile(
            leading: const Icon(Icons.celebration_outlined),
            title: Text(tr('${av.year} අලුත් අවුරුදු නැකත්', '${av.year} New Year nekath', '${av.year} புத்தாண்டு சுப நேரங்கள்'), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${avuruduLeft(av.dawn, _today)}\n${tr('උදාව ${avuruduDate(av.dawn)} ${avuruduTime(av.dawn)}', 'Dawns ${avuruduDate(av.dawn)} ${avuruduTime(av.dawn)}', 'பிறப்பு ${avuruduDate(av.dawn)} ${avuruduTime(av.dawn)}')}'),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AvuruduScreen(year: av))),
          ),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const Key('open_muhurta'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => MuhurtaScreen(positionsAt: widget.positionsAt, horoscopeFor: widget.horoscopeFor),
        )),
        icon: const Icon(Icons.event_available),
        label: Text(tr('සුබ නැකත් හොයන්න (මඟුල, ව්‍යාපාරය, බබා, ගෙදර ...)', 'Auspicious times (wedding, business, baby, house ...)', 'சுப நேரம் (திருமணம், வியாபாரம், குழந்தை, வீடு ...)')),
      ),
      if (profile != null) ...[
        const SizedBox(height: 8),
        _PeriodCard(
          key: ValueKey('period_${profile.id}_$_day'),
          name: profile.name,
          outlook: (n) => periodOutlook((widget.horoscopeFor ?? horoscopeOf)(profile), _day, n, _pos),
        ),
      ],
      if (isToday) PalmLessonCard(day: _day),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
        child: Text(tr('හැම ලග්නයකටම අද', 'Today for every lagna', 'ஒவ்வொரு லக்னத்திற்கும் இன்று'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      Text(tr('ඔයාගේ ලග්නය ඔබලා බලන්න. ලග්නය දන්නේ නැත්නම් "මගේ" එකේ ඔයාගේ උපන් විස්තර දාන්න, එතකොට ඔයාටම ගැලපෙන අද දවස උඩින්ම පෙන්වනවා.', 'Tap your lagna. Don\'t know it? Add your birth details under "Me" and your own day shows at the top.', 'உங்கள் லக்னத்தைத் தொடவும். தெரியாவிட்டால் "நான்" பகுதியில் பிறப்பு விவரங்களைச் சேர்க்கவும்.'), style: theme.textTheme.bodySmall),
      for (final r in dailyAll(moonRashi, day: _day, lucky: lucky)) _LagnaTile(r: r, dayLabel: dayLabel),
    ]);
  }
}

class _LithaCard extends StatelessWidget {
  const _LithaCard({required this.p});
  final Panchanga p;

  /// The moon's phase in everyday words.
  static String moonPhase(int tithi) {
    if (tithi == 29) return tr('අමාවක (හඳ නොපෙනෙන දවස)', 'New moon', 'அமாவாசை');
    if (tithi == 14) return tr('පසළොස්වක (පුර හඳ)', 'Full moon', 'பௌர்ணமி');
    return tithi < 15
        ? tr('හඳ වැඩෙන කාලය', 'Waxing moon', 'வளர்பிறை')
        : tr('හඳ අඩු වෙන කාලය', 'Waning moon', 'தேய்பிறை');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String t(DateTime? utc) => utc == null ? '' : hm(p.place, utc);
    Widget row(String k, String v, [String? term]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
                width: 120,
                child: term == null
                    ? Text(k, style: const TextStyle(fontWeight: FontWeight.w600))
                    : TermLabel(k, term, style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(child: Text(v)),
          ]),
        );
    final cautions = [
      if (p.amavaka) tr('අමාවක දවසක්', 'new moon day', 'அமாவாசை'),
      if (badYogas.contains(p.yoga)) tr('දවසේ යෝගය හොඳ නැහැ', 'the day\'s yoga is not good', 'யோகம் நல்லதல்ல'),
      if (isVishti(p.karana)) tr('අසුබ කාලයක් (විෂ්ටි) තියෙනවා', 'there is an inauspicious period (Vishti)', 'விஷ்டி கரணம் உள்ளது'),
    ];
    final good = cautions.isEmpty;
    final times = p.goodTimes.map((s) => '${t(s.start)} - ${t(s.end)}').join('\n');
    return Card(
      key: const Key('litha'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('අද දවස', 'Today', 'இன்று'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          Text(tr('වෙලාවල් ${p.place.name} අනුව', 'Times for Colombo', 'கொழும்பு நேரம்'), style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Container(
            key: const Key('day_verdict'),
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (good ? goodColor(scheme) : averageColor(scheme)).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              [
                if (p.poya != null) tr('අද ${p.poya} දිනයයි.', 'Today is ${p.poya}.', 'இன்று ${p.poya}.'),
                good
                    ? tr('අලුත් වැඩ පටන් ගන්න සාමාන්‍යයෙන් හොඳ දවසක්. රාහු කාලය විතරක් මඟ හරින්න.', 'A generally good day to start new work. Just avoid Rahu kalam.', 'புதிய வேலை தொடங்க பொதுவாக நல்ல நாள். ராகு காலத்தை மட்டும் தவிர்க்கவும்.')
                    : tr('අලුත් වැඩ පටන් ගන්න හොඳ දවසක් නෙවෙයි: ${cautions.join(', ')}.', 'Not a good day to start new work: ${cautions.join(', ')}.', 'புதிய வேலைக்கு நல்ல நாள் அல்ல: ${cautions.join(', ')}.'),
              ].join(' '),
              style: TextStyle(fontWeight: FontWeight.w600, color: good ? goodColor(scheme) : averageColor(scheme)),
            ),
          ),
          const SizedBox(height: 8),
          row(tr('ඉර පායන්නේ', 'Sunrise', 'சூரிய உதயம்'), t(p.sunrise)),
          row(tr('ඉර බහින්නේ', 'Sunset', 'சூரிய அஸ்தமனம்'), t(p.sunset)),
          row(tr('හඳ', 'Moon', 'சந்திரன்'), moonPhase(p.tithi), 'tithi'),
          row(tr('අද නැකත', 'Nakshatra', 'நட்சத்திரம்'), '${nakathL[p.nakath]}${p.nakathEnds != null ? tr('  (${t(p.nakathEnds)} දක්වා)', '  (until ${t(p.nakathEnds)})', '  (${t(p.nakathEnds)} வரை)') : ''}', 'nakath'),
          row(tr('රාහු කාලය', 'Rahu kalam', 'ராகு காலம்'), tr('${t(p.rahuKalaya.start)} - ${t(p.rahuKalaya.end)}\nමේ වෙලාවේ අලුත් වැඩ පටන් ගන්න එපා', '${t(p.rahuKalaya.start)} - ${t(p.rahuKalaya.end)}\nDon\'t start new work in this time', '${t(p.rahuKalaya.start)} - ${t(p.rahuKalaya.end)}\nபுதிய வேலை தொடங்க வேண்டாம்'), 'rahu'),
          row(tr('හොඳ වෙලාවල්', 'Good times', 'நல்ல நேரம்'), times.isEmpty ? '—' : times),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const Key('litha_more'),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 6),
              title: Text(tr('ලිතේ වැඩි විස්තර (තිථිය, යෝගය, කරණය, හෝරා)', 'Almanac details (tithi, yoga, karana, horas)', 'பஞ்சாங்க விவரங்கள் (திதி, யோகம், கரணம், ஹோரை)'), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              children: [
                row(tr('තිථිය', 'Tithi', 'திதி'), '${tithiName(p.tithi)}${p.tithiEnds != null ? tr('  (${t(p.tithiEnds)} දක්වා)', '  (until ${t(p.tithiEnds)})', '  (${t(p.tithiEnds)} வரை)') : ''}', 'tithi'),
                row(tr('යෝගය', 'Yoga', 'யோகம்'), '${yogaSi[p.yoga]}${badYogas.contains(p.yoga) ? tr(' (අසුබ)', ' (inauspicious)', ' (அசுபம்)') : tr(' (හොඳයි)', ' (fine)', ' (நல்லது)')}', 'yoga'),
                row(tr('කරණය', 'Karana', 'கரணம்'), '${karanaSi(p.karana)}${isVishti(p.karana) ? tr(' (අසුබ)', ' (inauspicious)', ' (அசுபம்)') : ''}', 'karana'),
                row(tr('සුබ හෝරා', 'Good horas', 'சுப ஹோரைகள்'), p.horas.where((h) => h.subha).map((h) => '${t(h.span.start)}-${t(h.span.end)} (${h.lord.loc})').join('\n'), 'hora'),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

Widget _stars(int n) => StarRow(n);

class _PersonalCard extends StatelessWidget {
  const _PersonalCard({required this.profile, required this.profiles, required this.reading, required this.dayLabel, required this.onPick, this.isToday = true});
  final bool isToday;
  final String dayLabel;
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
              child: Text(
                  profile.relation == Relation.self
                      ? (isToday ? tr('ඔයාගේ අද දවස', 'Your day today', 'உங்கள் இன்றைய நாள்') : tr('ඔයාගේ දවස', 'Your day', 'உங்கள் நாள்'))
                      : tr('${profile.name} ගේ ${isToday ? 'අද දවස' : 'දවස'}', '${profile.name}\'s day', isToday ? '${profile.name} - இன்று' : profile.name),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            _stars(reading.stars),
            IconButton(
              key: const Key('share_day'),
              tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
              icon: const Icon(Icons.share, color: Colors.white, size: 20),
              onPressed: () => shareCard(
                context,
                ShareCard(
                  kicker: dayLabel,
                  title: tr('${profile.name} ගේ අද', '${profile.name}\'s day', '${profile.name} - இன்று'),
                  stars: reading.stars,
                  body: reading.text,
                  lines: [
                    if (reading.taraText != null) reading.taraText!,
                    tr('සුබ වර්ණය: ${reading.colour} · සුබ අංකය: ${reading.number}', 'Lucky colour: ${reading.colour} · number: ${reading.number}', 'அதிர்ஷ்ட நிறம்: ${reading.colour} · எண்: ${reading.number}'),
                  ],
                ),
                fileName: 'ada-palapala.png',
                text: tr('මගේ අද පලාපල', 'My forecast today', 'என் இன்றைய பலன்'),
              ),
            ),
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
          if (reading.stars <= 2)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('🪔 ${tr('පිළියම', 'Remedy', 'பரிகாரம்')}: $weakDayAdvice', key: const Key('weak_day')),
            ),
          const SizedBox(height: 4),
          Text(tr('සුබ වර්ණය: ${reading.colour}   ·   සුබ අංකය: ${reading.number}', 'Lucky colour: ${reading.colour}   ·   number: ${reading.number}', 'அதிர்ஷ்ட நிறம்: ${reading.colour}   ·   எண்: ${reading.number}'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
        ]),
      ),
    );
  }
}

/// "සතිය / මාසය" for the chosen chart: one row per day for the week, a
/// coloured calendar for 30 days, the best days and the careful ones.
class _PeriodCard extends StatefulWidget {
  const _PeriodCard({super.key, required this.name, required this.outlook});
  final String name;
  final PeriodOutlook Function(int days) outlook;

  @override
  State<_PeriodCard> createState() => _PeriodCardState();
}

class _PeriodCardState extends State<_PeriodCard> {
  int _days = 7;
  final _cache = <int, PeriodOutlook>{};

  static Color _colour(int stars) => switch (stars) {
        >= 4 => const Color(0xFF2E7D32),
        3 => const Color(0xFF9E9D24),
        _ => const Color(0xFFC62828),
      };

  String _date(DateTime d) => '${monthL[d.month - 1]} ${d.day}';

  Widget _line(IconData icon, Color c, String text, ThemeData theme) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 16, color: c),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = _cache[_days] ??= widget.outlook(_days);
    return Card(
      key: const Key('period_card'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(tr('${widget.name} ගේ ඉදිරි දවස්', '${widget.name}: days ahead', '${widget.name} - வரும் நாட்கள்'),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            SegmentedButton<int>(
              key: const Key('period_toggle'),
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: 7, label: Text(tr('සතිය', 'Week', 'வாரம்'))),
                ButtonSegment(value: 30, label: Text(tr('මාසය', 'Month', 'மாதம்'))),
              ],
              selected: {_days},
              onSelectionChanged: (s) => setState(() => _days = s.first),
            ),
          ]),
          const SizedBox(height: 8),
          Text(o.summary, key: const Key('period_summary'), style: const TextStyle(height: 1.5)),
          const SizedBox(height: 8),
          if (_days == 7)
            for (final d in o.days)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: _colour(d.stars), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${_date(d.day)}  ·  ${weekdayL[d.day.weekday]}', style: theme.textTheme.bodySmall)),
                  _stars(d.stars),
                ]),
              )
          else
            Wrap(spacing: 4, runSpacing: 4, children: [
              for (final d in o.days)
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _colour(d.stars).withValues(alpha: 0.18), borderRadius: BorderRadius.circular(8), border: Border.all(color: _colour(d.stars))),
                  child: Text('${d.day.day}', style: TextStyle(fontWeight: FontWeight.w700, color: _colour(d.stars))),
                ),
            ]),
          if (_days != 7) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 12, children: [
              for (final (s, l) in [(4, tr('හොඳයි', 'Good', 'நல்லது')), (3, tr('සාමාන්‍යයි', 'Fair', 'சுமார்')), (1, tr('පරිස්සමින්', 'Careful', 'கவனம்'))])
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: _colour(s), shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(l, style: theme.textTheme.bodySmall),
                ]),
            ]),
          ],
          const SizedBox(height: 8),
          if (o.best.isNotEmpty)
            _line(Icons.thumb_up_alt_outlined, _colour(5), '${tr('හොඳම දවස්', 'Best days', 'சிறந்த நாட்கள்')}: ${o.best.map((d) => _date(d.day)).join(', ')}', theme),
          if (o.careful.isNotEmpty)
            _line(Icons.warning_amber_rounded, _colour(1), '${tr('පරිස්සම් වෙන්න', 'Take care', 'கவனம்')}: ${o.careful.take(8).map((d) => _date(d.day)).join(', ')}', theme),
        ]),
      ),
    );
  }
}

class _LagnaTile extends StatelessWidget {
  const _LagnaTile({required this.r, required this.dayLabel});
  final DailyReading r;
  final String dayLabel;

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
            Row(children: [
              Expanded(
                child: Text(tr('සුබ වර්ණය: ${r.colour}   ·   සුබ අංකය: ${r.number}', 'Lucky colour: ${r.colour}   ·   number: ${r.number}', 'அதிர்ஷ்ட நிறம்: ${r.colour}   ·   எண்: ${r.number}'), style: Theme.of(context).textTheme.bodySmall),
              ),
              IconButton(
                tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
                icon: const Icon(Icons.share, size: 20),
                onPressed: () => shareCard(
                  context,
                  ShareCard(
                    kicker: dayLabel,
                    title: tr('${rashiL[r.lagna]} ලග්නයට අද', '${rashiL[r.lagna]} lagna today', '${rashiL[r.lagna]} லக்னம் இன்று'),
                    stars: r.stars,
                    body: r.text,
                    lines: [tr('සුබ වර්ණය: ${r.colour} · සුබ අංකය: ${r.number}', 'Lucky colour: ${r.colour} · number: ${r.number}', 'அதிர்ஷ்ட நிறம்: ${r.colour} · எண்: ${r.number}')],
                  ),
                  fileName: 'lagna-${r.lagna + 1}.png',
                  text: tr('${rashiL[r.lagna]} ලග්නයට අද පලාපල', '${rashiL[r.lagna]} lagna today', '${rashiL[r.lagna]} லக்னம் இன்று'),
                ),
              ),
            ]),
          ],
        ),
      );
}

/// No saved chart yet: say what the personal card would give.
class _NoChartCard extends StatelessWidget {
  const _NoChartCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('no_chart'),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        leading: Icon(Icons.person_add_alt_1, color: theme.colorScheme.primary),
        title: Text(tr('ඔයාටම ගැලපෙන අද දවස බලන්න', 'See a day made for you', 'உங்களுக்கான இன்றைய நாள்'), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(tr('ඔයාගේ උපන් විස්තර එක පාරක් දාන්න.', 'Add your birth details once.', 'உங்கள் பிறப்பு விவரங்களை ஒரு முறை சேர்க்கவும்.')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openNewProfile(context, relation: Relation.self),
      ),
    );
  }
}
