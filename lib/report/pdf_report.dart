/// Palapala report as a PDF.
///
/// The PDF library cannot shape Sinhala letters (yansaya, rakaransaya,
/// pili join wrongly), so every block is drawn by Flutter's own text engine
/// into a picture first, and the pictures are placed on A4 pages. The text
/// is therefore not selectable in the PDF, but it always looks right.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../engine/birth_details.dart';
import '../engine/constants.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../palapala/horizon.dart';
import '../palapala/palapala.dart';
import '../palapala/texts_si.dart';
import '../ui/chart_painter.dart';
import '../ui/theme.dart';
import '../app_info.dart';

/// Content width of an A4 page with 36 pt margins, in points. Blocks are
/// laid out at this width, so 1 logical pixel = 1 PDF point.
const double _contentWidth = 595.28 - 72;

/// Draws [child] off screen at [width] and returns a PNG.
Future<Uint8List> renderWidgetToPng(Widget child,
    {double width = _contentWidth, double? pixelRatio}) async {
  final boundary = RenderRepaintBoundary();
  final view = ui.PlatformDispatcher.instance.implicitView ??
      ui.PlatformDispatcher.instance.views.first;
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(alignment: Alignment.topLeft, child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(Size(width, 4000)),
      devicePixelRatio: 1,
    ),
  );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final buildOwner = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: Theme(
        data: buildTheme(Brightness.light),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(
              fontFamily: 'NotoSansSinhala',
              fontSize: 11,
              height: 1.5,
              color: Color(0xFF222222),
            ),
            // A min-size Column gives the block unbounded height, so it
            // takes only the height it needs.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SizedBox(width: width, child: child)],
            ),
          ),
        ),
      ),
    ),
  ).attachToRenderTree(buildOwner);
  buildOwner.buildScope(root);
  buildOwner.finalizeTree();
  pipelineOwner.flushLayout();
  pipelineOwner.flushCompositingBits();
  pipelineOwner.flushPaint();
  final image = await boundary.toImage(pixelRatio: pixelRatio ?? (kIsWeb ? 2 : 3));
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

String _two(int v) => v.toString().padLeft(2, '0');
String _date(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// The blocks of the report, top to bottom. Each one is kept short enough
/// to fit on a page; long sections are split into one block per paragraph.
List<Widget> reportBlocks(Horoscope h, List<PalapalaSection> sections, DateTime now) {
  final i = h.input;
  final moon = h.of(Graha.chandra);
  final maha = h.mahaAt(now);
  final antara = h.antaraAt(now);
  const maroon = brandMaroon;
  const label = TextStyle(fontSize: 9, color: Color(0xFF8A7F80));

  Widget stat(String k, String v) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, style: const TextStyle(fontSize: 9, color: Color(0xCCFFFFFF))),
          Text(v, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
        ]),
      );

  final blocks = <Widget>[
    // Title card.
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: headerGradient(const ColorScheme.light()),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$appName · පලාපල වාර්තාව',
            style: const TextStyle(fontSize: 10, color: brandGold, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(i.name.isEmpty ? 'හඳහන' : i.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(
          '${i.year}-${_two(i.month)}-${_two(i.day)}'
          '${i.timeKnown ? '  ·  ${_two(i.hour)}:${_two(i.minute)}' : '  ·  වේලාව නොදනී'}  ·  ${i.placeName}',
          style: const TextStyle(fontSize: 10, color: Color(0xDDFFFFFF)),
        ),
        const SizedBox(height: 12),
        Row(children: [
          stat('ලග්නය', h.lagnaRashi == null ? '—' : rashiSi[h.lagnaRashi!]),
          stat('චන්ද්‍ර රාශිය', rashiSi[moon.rashi]),
          stat('නැකත', '${nakathSi[h.janmaNakath]} ${h.janmaPada}'),
          if (maha != null)
            stat('දැන් දශාව', '${maha.graha.si}${antara != null ? ' / ${antara.graha.si}' : ''}'),
        ]),
      ]),
    ),
    const SizedBox(height: 14),
    // Chart + graha table side by side.
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 230, child: KendarayaChart(horoscope: h)),
      const SizedBox(width: 16),
      Expanded(
        child: Table(
          columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1.3), 2: FlexColumnWidth(1.6), 3: FlexColumnWidth(0.6)},
          border: const TableBorder(horizontalInside: BorderSide(color: Color(0xFFE8DEDF), width: 0.6)),
          children: [
            const TableRow(children: [
              Text('ග්‍රහයා', style: label),
              Text('රාශිය', style: label),
              Text('නැකත', style: label),
              Text('භාව', style: label),
            ]),
            if (h.lagnaLongitude != null)
              TableRow(children: [
                const Text('ලග්නය', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                Text('${rashiSi[h.lagnaRashi!]} ${degInRashi(h.lagnaLongitude!)}', style: const TextStyle(fontSize: 10)),
                Text(nakathSi[nakathOf(h.lagnaLongitude!)], style: const TextStyle(fontSize: 10)),
                const Text('1', style: TextStyle(fontSize: 10)),
              ]),
            for (final p in h.grahas)
              TableRow(children: [
                Text('${p.graha.si}${p.vakri ? ' (ව)' : ''}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                Text('${rashiSi[p.rashi]} ${degInRashi(p.longitude)}', style: const TextStyle(fontSize: 10)),
                Text('${nakathSi[p.nakath]} ${p.pada}', style: const TextStyle(fontSize: 10)),
                Text('${p.bhava}', style: const TextStyle(fontSize: 10)),
              ]),
          ],
        ),
      ),
    ]),
    const SizedBox(height: 6),
    Text('අයනාංශය: ලාහිරි ${h.ayanamsa.toStringAsFixed(4)}°  ·  (ව) = වක්‍ර  ·  '
        'කේන්දරයේ අංක = රාශි (1 මේෂ ... 12 මීන)', style: label),
    const SizedBox(height: 4),
    Text(_birthDetailsLine(h), style: const TextStyle(fontSize: 10, height: 1.5)),
    if (lagnaSandhi(h) != null) ...[
      const SizedBox(height: 4),
      Text(lagnaSandhi(h)!.si,
          style: const TextStyle(fontSize: 10, height: 1.5, color: Color(0xFFB3261E))),
    ],
    const SizedBox(height: 10),
    // Maha dasha list.
    PdfSectionTitle('විංශෝත්තරී මහ දශා (ඉදිරි අවුරුදු $forecastYears දක්වා)'),
    Wrap(spacing: 6, runSpacing: 6, children: [
      for (final m in h.dasha.where((m) => inForecast(m.start, now)))
        Container(
          width: (_contentWidth - 18) / 4,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: m.contains(now) ? brandGold.withValues(alpha: 0.25) : const Color(0xFFF6F0EE),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${m.graha.si}${m.contains(now) ? '  (දැන්)' : ''}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
            Text('${_date(m.start)} සිට ${_date(m.end)}', style: const TextStyle(fontSize: 8.5)),
          ]),
        ),
    ]),
    const SizedBox(height: 10),
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFFFFF4DC), borderRadius: BorderRadius.circular(6)),
      child: const Text(draftNotice, style: TextStyle(fontSize: 9)),
    ),
  ];

  for (final s in sections) {
    blocks.add(Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PdfSectionTitle(s.stars == null
            ? s.title
            : '${s.title}  (තක්සේරුව 5න් ${s.stars})'),
        if (s.intro != null)
          Text(s.intro!, style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B6163))),
      ]),
    ));
    for (final p in s.items) {
      blocks.add(Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (p.heading != null)
            Text(p.heading!,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: switch (p.tone) {
                    PalapalaTone.good => const Color(0xFF2E7D32),
                    PalapalaTone.hard => const Color(0xFFB3261E),
                    PalapalaTone.mixed => const Color(0xFFB7791F),
                    null => maroon,
                  },
                )),
          Text(p.text),
        ]),
      ));
    }
  }
  return blocks;
}

/// Section heading used in the PDFs.
class PdfSectionTitle extends StatelessWidget {
  const PdfSectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.only(bottom: 3),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: brandGold, width: 1.2)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: brandMaroon)),
      );
}

/// Builds the whole PDF.
Future<Uint8List> buildPalapalaPdf(Horoscope h, {DateTime? now}) async {
  final t = now ?? DateTime.now().toUtc();
  Map<Graha, double>? transits;
  try {
    transits = currentPositions(SwephEphemeris(), t);
  } catch (_) {}
  final sections = buildPalapala(h, now: t, transits: transits);
  return blocksToPdf(reportBlocks(h, sections, t), title: '$appName - ${h.input.name}');
}

/// Draws each block and places them on A4 pages.
Future<Uint8List> blocksToPdf(List<Widget> blocks, {required String title}) async {
  final images = <pw.MemoryImage>[];
  for (final b in blocks) {
    images.add(pw.MemoryImage(await renderWidgetToPng(b)));
  }
  final doc = pw.Document(title: title, creator: '$appName app');
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(36),
    footer: (ctx) => pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Text('$appName  ·  ${ctx.pageNumber} / ${ctx.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
    ),
    build: (_) => [for (final img in images) pw.Image(img, width: _contentWidth)],
  ));
  return doc.save();
}

/// File name like lagnachat-Nimal-1990-05-15.pdf (ASCII only).
String reportFileName(Horoscope h) {
  final i = h.input;
  final safe = i.name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return '$appFileSlug-${safe.isEmpty ? '' : '$safe-'}${i.year}-${_two(i.month)}-${_two(i.day)}.pdf';
}

/// Builds the PDF and opens the share / save sheet (download on web).
Future<void> sharePalapalaPdf(Horoscope h) async {
  final bytes = await buildPalapalaPdf(h);
  await Printing.sharePdf(bytes: bytes, filename: reportFileName(h));
}

/// Upan dawasa, ishta kalaya, shaka warsha and dasha shesha in one line.
String _birthDetailsLine(Horoscope h) {
  final i = h.input;
  final ishta = ishtaKalaya(i);
  final shesha = dashaShesha(h);
  return [
    'උපන් දවස: ${weekdaySi[sinhalaWeekday(i)]}',
    if (ishta != null) 'සූර්යෝදය: ${localHm(i, ishta.sunriseUtc)}',
    if (ishta != null) 'ඉෂ්ට කාලය: පැය ${ishta.ghati} විනාඩි ${ishta.vinadi}',
    'ශක වර්ෂ ${shakaWarsha(h)} (${raviMasaya(h)} රවි මාසය)',
    'ශේෂ දශාව: ${shesha.graha.si} අවු. ${shesha.years} මා. ${shesha.months} දි. ${shesha.days}',
  ].join('  ·  ');
}
