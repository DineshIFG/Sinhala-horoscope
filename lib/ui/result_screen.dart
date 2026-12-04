import 'package:flutter/material.dart';

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import 'chart_painter.dart';

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.horoscope});

  final Horoscope horoscope;

  @override
  Widget build(BuildContext context) {
    final title = horoscope.input.name.isEmpty ? 'හඳහන' : horoscope.input.name;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'කේන්දරය'),
              Tab(text: 'ග්‍රහයන්'),
              Tab(text: 'දශා'),
              Tab(text: 'පලාපල'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ChartTab(h: horoscope),
            _GrahaTab(h: horoscope),
            _DashaTab(h: horoscope),
            _PalapalaTab(h: horoscope),
          ],
        ),
      ),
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
    return ListView(padding: const EdgeInsets.all(16), children: [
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
      const SizedBox(height: 12),
      if (!i.timeKnown)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text('වේලාව නොදන්නා නිසා මෙය චන්ද්‍ර කේන්දරයයි (චන්ද්‍රයා ඉන්න රාශිය 1 වන කොටුව).'),
        ),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: KendarayaChart(horoscope: h),
        ),
      ),
      const SizedBox(height: 8),
      Text(rashiLegend(), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Text('(ව) = වක්‍ර', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

class _GrahaTab extends StatelessWidget {
  const _GrahaTab({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    String notes(GrahaPosition p) => [
          if (p.uchcha) 'උච්ච',
          if (p.swakshethra) 'ස්වක්ෂේත්‍ර',
          if (p.neecha) 'නීච',
          if (p.vakri) 'වක්‍ර',
        ].join(', ');
    return ListView(padding: const EdgeInsets.all(8), children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 16,
          columns: const [
            DataColumn(label: Text('ග්‍රහයා')),
            DataColumn(label: Text('රාශිය')),
            DataColumn(label: Text('අංශක')),
            DataColumn(label: Text('නැකත')),
            DataColumn(label: Text('භාවය')),
            DataColumn(label: Text('සටහන')),
          ],
          rows: [
            if (h.lagnaLongitude != null)
              DataRow(cells: [
                const DataCell(Text('ලග්නය', style: TextStyle(fontWeight: FontWeight.w700))),
                DataCell(Text(rashiSi[h.lagnaRashi!])),
                DataCell(Text(degInRashi(h.lagnaLongitude!))),
                DataCell(Text('${nakathSi[nakathOf(h.lagnaLongitude!)]} ${padaOf(h.lagnaLongitude!)}')),
                const DataCell(Text('1')),
                const DataCell(Text('')),
              ]),
            for (final p in h.grahas)
              DataRow(cells: [
                DataCell(Text(p.graha.si)),
                DataCell(Text(rashiSi[p.rashi])),
                DataCell(Text(degInRashi(p.longitude))),
                DataCell(Text('${nakathSi[p.nakath]} ${p.pada}')),
                DataCell(Text('${p.bhava}')),
                DataCell(Text(notes(p))),
              ]),
          ],
        ),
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
  const _PalapalaTab({required this.h});
  final Horoscope h;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    Map<Graha, double>? transits;
    try {
      transits = currentPositions(SwephEphemeris(), now);
    } catch (_) {}
    final sections = buildPalapala(h, now: now, transits: transits);
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(12), children: [
      Card(
        color: theme.colorScheme.tertiaryContainer,
        child: const Padding(padding: EdgeInsets.all(12), child: Text(draftNotice)),
      ),
      for (final s in sections)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (s.intro != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    s.intro!,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ),
              for (final p in s.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (p.heading != null)
                      Text(
                        p.heading!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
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
