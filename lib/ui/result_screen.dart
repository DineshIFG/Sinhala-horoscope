import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import '../ads/ad_service.dart';
import '../data/profile.dart';
import '../report/pdf_report.dart';
import '../chat/answers_si.dart';
import 'ask_tab.dart';
import 'chart_painter.dart';
import 'theme.dart';

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.horoscope, this.profile});

  final Horoscope horoscope;
  final Profile? profile;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final List<PalapalaSection> _sections;
  final _group = ValueNotifier(PalapalaGroup.general);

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
    final title = h.input.name.isEmpty ? 'හඳහන' : h.input.name;
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(title: Text(title), actions: [
          IconButton(
            key: const Key('pdf'),
            tooltip: 'පලාපල PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _downloadPdf(context, h),
          ),
        ]),
        bottomNavigationBar: const AdBanner(),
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
                  tabs: const [
                    Tab(text: 'කේන්දරය', height: 38),
                    Tab(text: 'ග්‍රහයන්', height: 38),
                    Tab(text: 'දශා', height: 38),
                    Tab(text: 'පලාපල', height: 38),
                    Tab(text: chatTabLabel, height: 38),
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
              Builder(
                builder: (context) => AskTab(
                  sections: _sections,
                  name: h.input.name,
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

Future<void> _downloadPdf(BuildContext context, Horoscope h) async {
  final messenger = ScaffoldMessenger.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Row(children: [
        CircularProgressIndicator(),
        SizedBox(width: 20),
        Expanded(child: Text('PDF එක හදනවා...')),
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
    messenger.showSnackBar(SnackBar(content: Text('PDF එක හදන්න බැරි වුණා: $e')));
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
          '${i.year}-${two(i.month)}-${two(i.day)}'
          '${i.timeKnown ? '  ·  ${two(i.hour)}:${two(i.minute)}' : '  ·  වේලාව නොදනී'}  ·  ${i.placeName}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
        ),
        const SizedBox(height: 14),
        Row(children: [
          stat('ලග්නය', h.lagnaRashi == null ? '—' : rashiSi[h.lagnaRashi!]),
          stat('චන්ද්‍ර රාශිය', rashiSi[moon.rashi]),
          stat('නැකත', '${nakathSi[h.janmaNakath]} ${h.janmaPada}'),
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
                  'දැන්: ${maha.graha.si} මහ දශාව${antara != null ? ' / ${antara.graha.si} අන්තර්' : ''}',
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
  const _Row(this.k, this.v);
  final String k, v;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 130, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(v)),
        ]),
      );
}

class _ChartTab extends StatelessWidget {
  const _ChartTab({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final i = h.input;
    final moon = h.of(Graha.chandra);
    String two(int v) => v.toString().padLeft(2, '0');
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
      if (!i.timeKnown)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text('වේලාව නොදන්නා නිසා මෙය චන්ද්‍ර කේන්දරයයි (චන්ද්‍රයා ඉන්න රාශිය 1 වන කොටුව).'),
        ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: KendarayaChart(horoscope: h),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(rashiLegend(), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Text('(ව) = වක්‍ර', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            _Row('උපන් දිනය', '${i.year}-${two(i.month)}-${two(i.day)}'
                '${i.timeKnown ? '  ${two(i.hour)}:${two(i.minute)}' : '  (වේලාව නොදනී)'}'),
            _Row('ස්ථානය', i.placeName),
            if (h.lagnaLongitude != null)
              _Row('ලග්නය',
                  '${rashiSi[h.lagnaRashi!]}  ${degInRashi(h.lagnaLongitude!)}'),
            _Row('චන්ද්‍ර රාශිය', rashiSi[moon.rashi]),
            _Row('නැකත', '${nakathSi[h.janmaNakath]}  (${h.janmaPada} පාදය)'),
            _Row('අයනාංශය', 'ලාහිරි ${h.ayanamsa.toStringAsFixed(4)}°'),
            _Row('UTC', '${_date(h.birthUtc)} ${two(h.birthUtc.hour)}:${two(h.birthUtc.minute)}'),
          ]),
        ),
      ),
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
          if (p.uchcha) 'උච්ච',
          if (p.swakshethra) 'ස්වක්ෂේත්‍ර',
          if (p.neecha) 'නීච',
          if (p.vakri) 'වක්‍ර',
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
                        color: (t == 'නීච' ? scheme.errorContainer : brandGold.withValues(alpha: 0.2)),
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
              Text('භාවය', style: theme.textTheme.labelSmall),
            ]),
          ]),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
      if (h.lagnaLongitude != null)
        row(
          short: 'ල',
          name: 'ලග්නය',
          rashi: rashiSi[h.lagnaRashi!],
          deg: degInRashi(h.lagnaLongitude!),
          nak: '${nakathSi[nakathOf(h.lagnaLongitude!)]} ${padaOf(h.lagnaLongitude!)}',
          bhava: '1',
        ),
      for (final p in h.grahas)
        row(
          short: p.graha.short,
          name: p.graha.si,
          rashi: rashiSi[p.rashi],
          deg: degInRashi(p.longitude),
          nak: '${nakathSi[p.nakath]} ${p.pada}',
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
          'විංශෝත්තරී දශා (අවුරුදු 120). උපන් විට ${h.dasha.first.graha.si} දශාවේ '
          'ඉතිරිය: අවුරුදු ${dashaBalanceYears(h.of(Graha.chandra).longitude).toStringAsFixed(2)}.',
        ),
      ),
      for (final m in h.dasha)
        Card(
          color: m.contains(now) ? scheme.primaryContainer : null,
          child: ExpansionTile(
            initiallyExpanded: m.contains(now),
            title: Text('${m.graha.si} මහ දශාව${m.contains(now) ? '  (දැන්)' : ''}'),
            subtitle: Text('${_date(m.start)}  →  ${_date(m.end)}'),
            children: [
              for (final a in m.antara)
                ListTile(
                  dense: true,
                  selected: a.contains(now),
                  title: Text('${m.graha.si} / ${a.graha.si}'),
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
