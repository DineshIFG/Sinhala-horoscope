import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';

import '../engine/birth_details.dart';
import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/navamsha.dart';
import '../palapala/horizon.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../data/profile.dart';
import '../report/pdf_report.dart';
import '../share/share_card.dart' show shareOrigin;
import '../chat/answers_si.dart';
import 'ask_tab.dart';
import 'baby_nakath_screen.dart';
import 'chart_painter.dart';
import 'extras_widgets.dart';
import 'home_screen.dart' show chatDayFor;
import 'theme.dart';
import '../i18n/lang.dart';
import '../i18n/plain.dart';
import '../app_info.dart';

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.horoscope, this.profile, this.initialTab = 0, this.initialGroup});

  final Horoscope horoscope;
  final Profile? profile;

  /// Tab to open first (0 chart ... 3 palapala, 5 questions).
  final int initialTab;

  /// Palapala part to show first (from the questions page).
  final PalapalaGroup? initialGroup;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final List<PalapalaSection> _sections;
  late final _group = ValueNotifier(widget.initialGroup ?? PalapalaGroup.general);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().toUtc();
    Map<Graha, double>? transits;
    try {
      transits = currentPositions(SwephEphemeris(), now);
    } catch (_) {}
    _sections = buildPalapala(widget.horoscope, now: now, transits: transits);
  }

  @override
  void dispose() {
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.horoscope;
    final title = h.input.name.isEmpty ? tr('හඳහන', 'Chart', 'ஜாதகம்') : h.input.name;
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 6,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(title: Text(title), actions: [
          const CoinChip(),
          IconButton(
            key: const Key('pdf'),
            tooltip: tr('පලාපල PDF', 'Forecast PDF', 'பலன் PDF'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _downloadPdf(context, h),
          ),
        ]),
        bottomNavigationBar: const AdBanner(safeBottom: true),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Header(h: h)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                color: Theme.of(context).scaffoldBackgroundColor,
                tabBar: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  labelColor: scheme.onPrimary,
                  unselectedLabelColor: scheme.onSurfaceVariant,
                  labelStyle: const TextStyle(fontFamily: 'NotoSansSinhala', fontWeight: FontWeight.w700),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 18),
                  tabs: [
                    Tab(text: tr('කේන්දරය', 'Chart', 'ஜாதகக் கட்டம்'), height: 38),
                    Tab(text: tr('ග්‍රහයෝ', 'Planets', 'கிரகங்கள்'), height: 38),
                    Tab(text: tr('ජීවිත කාල', 'Life periods', 'தசை காலங்கள்'), height: 38),
                    Tab(text: tr('පලාපල', 'Forecast', 'பலன்கள்'), height: 38),
                    Tab(text: tr('ලබන අවුරුද්ද', 'Year ahead', 'வரும் ஆண்டு'), height: 38),
                    Tab(text: tr(chatTabLabel, 'Ask', 'கேள்விகள்'), height: 38),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _ChartTab(h: h),
              _GrahaTab(h: h),
              _DashaTab(h: h),
              _PalapalaTab(sections: _sections, group: _group),
              YearAheadTab(h: h),
              Builder(
                builder: (context) => AskTab(
                  sections: _sections,
                  name: h.input.name,
                  profileId: widget.profile?.id,
                  day: () => chatDayFor(h),
                  onMore: (g) {
                    _group.value = g;
                    DefaultTabController.of(context).animateTo(3);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unlock key for the PDF of one horoscope.
String pdfUnlockKey(Horoscope h) => 'pdf:${horoscopeKey(h)}';

Future<void> _downloadPdf(BuildContext context, Horoscope h) async {
  final messenger = ScaffoldMessenger.of(context);
  final unlocked = await ensureUnlocked(context,
      key: pdfUnlockKey(h), cost: CoinRules.pdfCost, what: tr('සම්පූර්ණ පලාපල PDF', 'Full forecast PDF', 'முழு பலன் PDF'));
  if (!unlocked || !context.mounted) return;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: Row(children: [
        const CircularProgressIndicator(),
        const SizedBox(width: 20),
        Expanded(child: Text(tr('PDF එක හදනවා...', 'Making the PDF...', 'PDF உருவாக்கப்படுகிறது...'))),
      ]),
    ),
  );
  try {
    final bytes = await buildPalapalaPdf(h);
    if (context.mounted) Navigator.of(context).pop();
    await Printing.sharePdf(bytes: bytes, filename: reportFileName(h));
  } catch (e, st) {
    debugPrint('PDF error: $e\n$st');
    if (context.mounted) Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(tr('PDF එක හදන්න බැරි වුණා: $e', 'Could not make the PDF: $e', 'PDF உருவாக்க முடியவில்லை: $e'))));
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate({required this.tabBar, required this.color});
  final TabBar tabBar;
  final Color color;

  @override
  double get minExtent => 54;
  @override
  double get maxExtent => 54;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(
        color: color,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: tabBar,
      );

  @override
  bool shouldRebuild(covariant _TabBarDelegate old) => old.tabBar != tabBar;
}

/// Summary card: lagna, rashi, nakatha and current dasha at a glance.
class _Header extends StatelessWidget {
  const _Header({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final i = h.input;
    final moon = h.of(Graha.chandra);
    final now = DateTime.now().toUtc();
    final maha = h.mahaAt(now);
    final antara = h.antaraAt(now);
    String two(int v) => v.toString().padLeft(2, '0');
    Widget stat(String k, String v) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            const SizedBox(height: 2),
            Text(v,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
          ]),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: headerGradient(Theme.of(context).colorScheme),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          '${i.year}-${two(i.month)}-${two(i.day)}${i.timeKnown ? '  ·  ${two(i.hour)}:${two(i.minute)}' : tr('  ·  වේලාව නොදනී', '  ·  time unknown', '  ·  நேரம் தெரியாது')}  ·  ${i.placeName}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
        ),
        const SizedBox(height: 14),
        Row(children: [
          stat(tr('ලග්නය', 'Lagna', 'லக்னம்'), h.lagnaRashi == null ? '—' : rashiL[h.lagnaRashi!]),
          stat(tr('රාශිය', 'Moon sign', 'சந்திர ராசி'), rashiL[moon.rashi]),
          stat(tr('නැකත', 'Nakshatra', 'நட்சத்திரம்'), '${nakathL[h.janmaNakath]} ${h.janmaPada}'),
        ]),
        if (maha != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.timelapse, color: brandGold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('දැන්: ${maha.graha.loc} මහ දශාව${antara != null ? ' / ${antara.graha.loc} අන්තර්' : ''}', 'Now: ${maha.graha.loc} maha dasha${antara != null ? ' / ${antara.graha.loc} antara' : ''}', 'இப்போது: ${maha.graha.loc} மகா தசை${antara != null ? ' / ${antara.graha.loc} புக்தி' : ''}'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v, {this.term});
  final String k, v;
  final String? term;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 130,
              child: term == null
                  ? Text(k, style: const TextStyle(fontWeight: FontWeight.w600))
                  : TermLabel(k, term!, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(v)),
        ]),
      );
}

class _ChartTab extends StatefulWidget {
  const _ChartTab({required this.h});
  final Horoscope h;

  @override
  State<_ChartTab> createState() => _ChartTabState();
}

class _ChartTabState extends State<_ChartTab> {
  final _shareKey = GlobalKey();
  bool _sharing = false;

  /// Show the navamsha (D9) instead of the rashi chart.
  bool _d9 = false;

  Future<void> _share() async {
    final h = widget.h;
    final messenger = ScaffoldMessenger.of(context);
    final origin = shareOrigin(context);
    setState(() => _sharing = true);
    try {
      final boundary = _shareKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final name = h.input.name.isEmpty ? 'hadahana' : h.input.name;
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png', name: '$name-kendaraya.png'),
        ],
        fileNameOverrides: ['$name-kendaraya.png'],
        text: tr('$name ගේ කේන්දරය · $appName app', 'Chart of $name · $appName app', '$name ஜாதகம் · $appName app'),
        sharePositionOrigin: origin,
      ));
    } catch (e, st) {
      debugPrint('share error: $e\n$st');
      messenger.showSnackBar(SnackBar(content: Text(tr('Share කරන්න බැරි වුණා: $e', 'Could not share: $e', 'பகிர முடியவில்லை: $e'))));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    final i = h.input;
    final moon = h.of(Graha.chandra);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    String two(int v) => v.toString().padLeft(2, '0');
    final ishta = ishtaKalaya(i);
    final sandhi = lagnaSandhi(h);
    final shesha = dashaShesha(h);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
      if (!i.timeKnown)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(tr('වේලාව නොදන්නා නිසා මෙය චන්ද්‍ර කේන්දරයයි (චන්ද්‍රයා ඉන්න රාශිය 1 වන කොටුව).', 'Birth time is not known, so this is the Moon chart (the Moon\'s sign is house 1).', 'பிறந்த நேரம் தெரியாததால் இது சந்திர ஜாதகம் (சந்திரன் உள்ள ராசி 1-ஆம் வீடு).')),
        ),
      if (sandhi != null)
        Card(
          key: const Key('lagna_sandhi'),
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.warning_amber, color: scheme.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(child: Text(sandhi.si, style: TextStyle(color: scheme.onErrorContainer, height: 1.5))),
            ]),
          ),
        ),
      Center(
        child: SegmentedButton<bool>(
          key: const Key('chart_kind'),
          segments: [
            ButtonSegment(value: false, label: Text(tr('රාශි චක්‍රය', 'Rashi chart', 'ராசி கட்டம்'))),
            ButtonSegment(value: true, label: Text(tr('නවාංශකය', 'Navamsha', 'நவாம்சம்'))),
          ],
          selected: {_d9},
          onSelectionChanged: (s) => setState(() => _d9 = s.first),
        ),
      ),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              // Everything inside this boundary goes into the shared image.
              child: RepaintBoundary(
                key: _shareKey,
                child: Container(
                  color: Theme.of(context).cardColor,
                  padding: const EdgeInsets.all(4),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (i.name.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('${i.name}${_d9 ? tr('  (නවාංශකය)', '  (Navamsha)', '  (நவாம்சம்)') : ''}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    Text(
                      '${i.year}-${two(i.month)}-${two(i.day)}'
                      '${i.timeKnown ? '  ${two(i.hour)}:${two(i.minute)}' : ''}  ·  ${i.placeName}',
                      style: small,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: KendarayaChart(horoscope: _d9 ? navamshaOf(h) : h),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${h.lagnaRashi == null ? '' : '${tr('ලග්නය', 'Lagna', 'லக்னம்')} ${rashiL[h.lagnaRashi!]}  ·  '}${tr('නැකත', 'Nakshatra', 'நட்சத்திரம்')} ${nakathL[h.janmaNakath]} ${h.janmaPada}  ·  ${tr('(ව) = ආපස්සට යන (වක්‍ර)', '(R) = retrograde', '(வ) = வக்ரம்')}',
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                    Text(appName, style: small?.copyWith(color: scheme.outline, fontSize: 10)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(rashiLegend(), textAlign: TextAlign.center, style: small),
      const SizedBox(height: 8),
      Center(
        child: FilledButton.tonalIcon(
          key: const Key('share_chart'),
          onPressed: _sharing ? null : _share,
          icon: const Icon(Icons.share),
          label: Text(tr('කේන්දරය share කරන්න', 'Share the chart', 'ஜாதகத்தைப் பகிர்')),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            _Row(tr('උපන් දිනය', 'Birth date', 'பிறந்த தேதி'), '${i.year}-${two(i.month)}-${two(i.day)}${i.timeKnown ? '  ${two(i.hour)}:${two(i.minute)}' : tr('  (වේලාව නොදනී)', '  (time unknown)', '  (நேரம் தெரியாது)')}'),
            _Row(tr('උපන් දවස', 'Day of birth', 'பிறந்த கிழமை'), weekdayL[sinhalaWeekday(i)]),
            _Row(tr('ස්ථානය', 'Place', 'இடம்'), i.placeName),
            if (ishta != null) ...[
              _Row(tr('සූර්යෝදය', 'Sunrise', 'சூரிய உதயம்'), localHm(i, ishta.sunriseUtc)),
              _Row(tr('ඉෂ්ට කාලය', 'Ishta kala', 'இஷ்ட காலம்'), ishtaKalayaSi(ishta), term: 'ishta'),
            ],
            _Row(tr('ශක වර්ෂ', 'Shaka year', 'சக ஆண்டு'), tr('${shakaWarsha(h)}  ·  ${raviMasaya(h)} රවි මාසය', '${shakaWarsha(h)}  ·  Sun in ${rashiL[h.of(Graha.ravi).rashi]}', '${shakaWarsha(h)}  ·  சூரியன் ${rashiL[h.of(Graha.ravi).rashi]}')),
            if (h.lagnaLongitude != null)
              _Row(tr('ලග්නය', 'Lagna', 'லக்னம்'),
                  '${rashiL[h.lagnaRashi!]}  ${degInRashi(h.lagnaLongitude!)}', term: 'lagna'),
            _Row(tr('රාශිය (හඳ)', 'Moon sign', 'சந்திர ராசி'), rashiL[moon.rashi], term: 'rashi'),
            _Row(tr('උපන් නැකත', 'Nakshatra', 'நட்சத்திரம்'), tr('${nakathL[h.janmaNakath]}  (${h.janmaPada} පාදය)', '${nakathL[h.janmaNakath]}  (pada ${h.janmaPada})', '${nakathL[h.janmaNakath]}  (${h.janmaPada} ஆம் பாதம்)'), term: 'nakath'),
            _Row(tr('උපනිද්දී ඉතිරි දශාව', 'Dasha balance', 'தசா இருப்பு'), tr('${shesha.graha.loc}  අවු. ${shesha.years} මා. ${shesha.months} දි. ${shesha.days}', '${shesha.graha.loc}  ${shesha.years} y ${shesha.months} m ${shesha.days} d', '${shesha.graha.loc}  ${shesha.years} ஆ ${shesha.months} மா ${shesha.days} நா'), term: 'shesha'),
            _Row(tr('අයනාංශය', 'Ayanamsha', 'அயனாம்சம்'), tr('ලාහිරි ${h.ayanamsa.toStringAsFixed(4)}°', 'Lahiri ${h.ayanamsa.toStringAsFixed(4)}°', 'லாஹிரி ${h.ayanamsa.toStringAsFixed(4)}°'), term: 'ayanamsha'),
            _Row('UTC', '${_date(h.birthUtc)} ${two(h.birthUtc.hour)}:${two(h.birthUtc.minute)}'),
          ]),
        ),
      ),
      if (ishta != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(tr('ඉෂ්ට කාලය සාම්ප්‍රදායික පැය (ඝටි, විනාඩි 24) සහ විනාඩි (තත්පර 24) වලින්.', 'Ishta kala is in traditional ghati (24 minutes) and vinadi (24 seconds).', 'இஷ்ட காலம் பாரம்பரிய நாழிகை (24 நிமிடம்) மற்றும் விநாழிகை (24 விநாடி) அளவில்.'),
              style: small),
        ),
      const SizedBox(height: 12),
      if (isYoungChild(h)) BabyNakathCard(h: h),
      NameLettersCard(h: h),
    ]);
  }
}

class _GrahaTab extends StatelessWidget {
  const _GrahaTab({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    List<String> notes(GrahaPosition p) => [
          if (p.uchcha) tr('ශක්තිමත්ම', 'Exalted', 'உச்சம்'),
          if (p.swakshethra) tr('තමන්ගේ ගෙදර', 'Own sign', 'ஆட்சி'),
          if (p.neecha) tr('දුර්වල', 'Debilitated', 'நீசம்'),
          if (p.vakri) tr('ආපස්සට', 'Retrograde', 'வக்ரம்'),
        ];
    Widget row({required String short, required String name, required String rashi,
        required String deg, required String nak, required String bhava, List<String> tags = const []}) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: scheme.primaryContainer,
              child: Text(short, style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  for (final t in tags)
                    Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(
                        color: (t == tr('දුර්වල', 'Debilitated', 'நீசம்') ? scheme.errorContainer : brandGold.withValues(alpha: 0.2)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                ]),
                const SizedBox(height: 2),
                Text('$rashi $deg  ·  $nak',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ]),
            ),
            Column(children: [
              Text(bhava, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary)),
              Text(tr('කොටුව', 'House', 'பாவம்'), style: theme.textTheme.labelSmall),
            ]),
          ]),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
        child: Wrap(spacing: 16, children: [
          TermLabel(tr('ග්‍රහයාගේ බලය', 'Planet strength', 'கிரக பலம்'), 'strength', style: theme.textTheme.bodySmall),
          TermLabel(tr('කොටුව කියන්නේ?', 'What is a house?', 'பாவம் என்றால்?'), 'bhava', style: theme.textTheme.bodySmall),
        ]),
      ),
      if (h.lagnaLongitude != null)
        row(
          short: tr('ල', 'La', 'ல'),
          name: tr('ලග්නය', 'Lagna', 'லக்னம்'),
          rashi: rashiL[h.lagnaRashi!],
          deg: degInRashi(h.lagnaLongitude!),
          nak: '${nakathL[nakathOf(h.lagnaLongitude!)]} ${padaOf(h.lagnaLongitude!)}',
          bhava: '1',
        ),
      for (final p in h.grahas)
        row(
          short: p.graha.shortLoc,
          name: p.graha.loc,
          rashi: rashiL[p.rashi],
          deg: degInRashi(p.longitude),
          nak: '${nakathL[p.nakath]} ${p.pada}',
          bhava: '${p.bhava}',
          tags: notes(p),
        ),
    ]);
  }
}

class _DashaTab extends StatelessWidget {
  const _DashaTab({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final scheme = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(8), children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          tr('ජීවිතය ග්‍රහයන් 9 දෙනා පාලනය කරන කාල කොටස් (දශා) වලට බෙදලා. දැන් ගතවෙන කාලය පාට කරලා. ඉදිරියට අවුරුදු $forecastYears ක් දක්වා විතරයි පෙන්වන්නේ. උපදිනකොට ${h.dasha.first.graha.loc} දශාවේ ඉතිරිව තිබුණේ අවුරුදු ${dashaBalanceYears(h.of(Graha.chandra).longitude).toStringAsFixed(2)} යි.', 'Vimshottari dasha, shown up to $forecastYears years ahead. Balance of ${h.dasha.first.graha.loc} dasha at birth: ${dashaBalanceYears(h.of(Graha.chandra).longitude).toStringAsFixed(2)} years.', 'விம்சோத்தரி தசை, அடுத்த $forecastYears ஆண்டுகள் வரை. பிறப்பில் ${h.dasha.first.graha.loc} தசா இருப்பு: ${dashaBalanceYears(h.of(Graha.chandra).longitude).toStringAsFixed(2)} ஆண்டுகள்.'),
        ),
      ),
      for (final m in h.dasha.where((m) => inForecast(m.start, now)))
        Card(
          color: m.contains(now) ? scheme.primaryContainer : null,
          child: ExpansionTile(
            initiallyExpanded: m.contains(now),
            title: Text(tr('${m.graha.loc} මහ දශාව${m.contains(now) ? '  (දැන්)' : ''}', '${m.graha.loc} maha dasha${m.contains(now) ? '  (now)' : ''}', '${m.graha.loc} மகா தசை${m.contains(now) ? '  (இப்போது)' : ''}')),
            subtitle: Text('${_date(m.start)}  →  ${_date(m.end)}'),
            children: [
              for (final a in m.antara.where((a) => inForecast(a.start, now)))
                ListTile(
                  dense: true,
                  selected: a.contains(now),
                  title: Text('${m.graha.loc} / ${a.graha.loc}'),
                  trailing: Text('${_date(a.start)} → ${_date(a.end)}'),
                ),
            ],
          ),
        ),
    ]);
  }
}

class _PalapalaTab extends StatelessWidget {
  const _PalapalaTab({required this.sections, required this.group});
  final List<PalapalaSection> sections;
  final ValueNotifier<PalapalaGroup> group;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: group,
        builder: (context, g, _) => _build(context, g),
      );

  Widget _build(BuildContext context, PalapalaGroup selected) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = sections.where((s) => s.group == selected).toList();
    Color toneColor(PalapalaTone t) => switch (t) {
          PalapalaTone.good => const Color(0xFF2E7D32),
          PalapalaTone.mixed => const Color(0xFFB7791F),
          PalapalaTone.hard => scheme.error,
        };
    return ListView(padding: const EdgeInsets.all(12), children: [
      SizedBox(
        height: 42,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final g in PalapalaGroup.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                key: Key('group-${g.name}'),
                label: Text(g.si),
                selected: g == selected,
                onSelected: (_) => group.value = g,
              ),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      if (selected == PalapalaGroup.general)
        Card(
          color: scheme.tertiaryContainer,
          child: const Padding(padding: EdgeInsets.all(12), child: Text(draftNotice)),
        ),
      for (final s in shown)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.title, style: theme.textTheme.titleMedium)),
                if (s.stars != null)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(i <= s.stars! ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 20, color: brandGold),
                  ]),
              ]),
              const SizedBox(height: 8),
              if (s.intro != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(s.intro!, style: theme.textTheme.bodySmall?.copyWith(height: 1.5)),
                ),
              for (final p in s.items)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: p.tone == null ? null : const EdgeInsets.only(left: 10),
                  decoration: p.tone == null
                      ? null
                      : BoxDecoration(
                          border: Border(left: BorderSide(color: toneColor(p.tone!), width: 3)),
                        ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (p.heading != null)
                      Text(
                        p.heading!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: p.tone == null ? scheme.primary : toneColor(p.tone!),
                        ),
                      ),
                    Text(p.text, style: const TextStyle(height: 1.5)),
                  ]),
                ),
            ]),
          ),
        ),
    ]);
  }
}
