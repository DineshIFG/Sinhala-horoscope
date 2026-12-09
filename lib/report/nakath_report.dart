/// Nakath PDFs: the baby's nakath sheet and one event's list of good times.
library;

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../engine/baby_nakath.dart';
import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/muhurta.dart';
import '../engine/panchanga.dart';
import '../palapala/name_letters.dart';
import '../palapala/remedies.dart';
import '../ui/theme.dart';
import 'pdf_report.dart';
import '../app_info.dart';

String _two(int v) => v.toString().padLeft(2, '0');
String _ymd(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
const _weekdaySi = ['', 'සඳුදා', 'අඟහරුවාදා', 'බදාදා', 'බ්‍රහස්පතින්දා', 'සිකුරාදා', 'සෙනසුරාදා', 'ඉරිදා'];

const String nakathNotice = 'මේවා ලිතේ (පංචාංගයේ) දළ සුබ කාල පමණි. ලග්නය සහිත, මිනිත්තුවට නිවැරදි '
    'නැකත පළපුරුදු ජ්‍යොතිෂවේදියෙකුගෙන් ලබා ගන්න. වේලාවන් කොළඹ අනුවයි.';

Widget _title(String kind, String name, String line) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: headerGradient(const ColorScheme.light()), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$appName · $kind', style: const TextStyle(fontSize: 10, color: brandGold, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(line, style: const TextStyle(fontSize: 10, color: Color(0xDDFFFFFF))),
      ]),
    );

Widget _window(MuhurtaWindow w, int n) {
  const place = LithaPlace();
  return Container(
    margin: const EdgeInsets.only(top: 6),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: n == 1 ? brandGold.withValues(alpha: 0.18) : const Color(0xFFF6F0EE),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 22, child: Text('$n.', style: const TextStyle(fontWeight: FontWeight.w700))),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_ymd(w.day)}  ${_weekdaySi[w.day.weekday]}   ·   ${hm(place, w.span.start)} - ${hm(place, w.span.end)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(w.reasons.join('  ·  '), style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B6163))),
        ]),
      ),
    ]),
  );
}

Widget _remedy(Remedy r) => Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFFEAF5EA), borderRadius: BorderRadius.circular(6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('පිළියම්: ${r.title}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E7D32))),
        Text('හොඳම දවස: ${r.day}', style: const TextStyle(fontSize: 10)),
        for (final s in r.steps) Text('•  $s', style: const TextStyle(fontSize: 10)),
        Text(r.care, style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B6163))),
      ]),
    );

List<Widget> babyNakathBlocks(BabyNakathPlan plan) {
  final h = plan.baby;
  final i = h.input;
  final blocks = <Widget>[
    _title('බබාගේ නැකත් පත්‍රය', i.name.isEmpty ? 'බබා' : i.name,
        'උපන්දිනය ${i.year}-${_two(i.month)}-${_two(i.day)}${i.timeKnown ? '  ${_two(i.hour)}:${_two(i.minute)}' : ''}  ·  ${i.placeName}'),
    const SizedBox(height: 12),
    const PdfSectionTitle('උපත'),
    Text('උපන් නැකත: ${nakathSi[h.janmaNakath]} (${h.janmaPada} වන පාදය)  ·  '
        'රාශිය: ${rashiSi[h.of(Graha.chandra).rashi]}'
        '${h.lagnaRashi == null ? '' : '  ·  ලග්නය: ${rashiSi[h.lagnaRashi!]}'}'),
    if (plan.gandaMoola) ...[
      const Text('දරුවා උපන්නේ ගණ්ඩ මූල (ගණ්ඩාන්ත) කාලයේයි. පහත පිළියම් කිරීම සිරිතයි.',
          style: TextStyle(color: Color(0xFFB3261E))),
      _remedy(gandaMoolaRemedy),
    ] else
      const Text('ගණ්ඩ මූල (ගණ්ඩාන්ත) දෝෂයක් නැත.', style: TextStyle(color: Color(0xFF2E7D32))),
    const SizedBox(height: 10),
    const PdfSectionTitle('නමට ගැළපෙන මුල් අකුරු'),
    Text(nameLettersSi(nameLettersFor(h))),
  ];
  for (final e in plan.events) {
    blocks.add(Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PdfSectionTitle(e.event.si),
        if (e.past)
          const Text('මේ කාලය දැනටමත් පහු වෙලා.', style: TextStyle(color: Color(0xFF8A7F80)))
        else if (e.windows.isEmpty)
          Text('${_ymd(e.from)} සිට දින ${e.days} තුළ ගැළපෙන නැකතක් හමු නොවුණා. ජ්‍යොතිෂවේදියෙකුගෙන් අහන්න.')
        else ...[
          Text('${_ymd(e.from)} සිට දින ${e.days} තුළ හොඳම නැකත්:', style: const TextStyle(fontSize: 10)),
          for (var k = 0; k < e.windows.length; k++) _window(e.windows[k], k + 1),
        ],
      ]),
    ));
  }
  blocks.addAll([
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFFFFF4DC), borderRadius: BorderRadius.circular(6)),
      child: const Text(nakathNotice, style: TextStyle(fontSize: 9)),
    ),
  ]);
  return blocks;
}

List<Widget> muhurtaBlocks(MuhurtaEvent event, List<MuhurtaWindow> windows, DateTime from, int days, List<Horoscope> people) {
  final names = people.map((h) => h.input.name).where((n) => n.isNotEmpty).join(', ');
  return [
    _title('සුබ නැකත්', event.si,
        '${_ymd(from)} සිට දින $days${names.isEmpty ? '' : '  ·  $names සඳහා'}'),
    const SizedBox(height: 8),
    for (var k = 0; k < windows.length; k++) _window(windows[k], k + 1),
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFFFFF4DC), borderRadius: BorderRadius.circular(6)),
      child: const Text('$nakathNotice ${'රාහු කාලය, අසුබ තිථි, යෝග හා කරණ ඉවත් කර ඇත.'}', style: TextStyle(fontSize: 9)),
    ),
  ];
}

String _safe(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');

Future<void> shareBabyNakathPdf(BabyNakathPlan plan) async {
  final bytes = await blocksToPdf(babyNakathBlocks(plan), title: '$appName - baby nakath');
  final n = _safe(plan.baby.input.name);
  await Printing.sharePdf(bytes: bytes, filename: '$appFileSlug-baby-nakath${n.isEmpty ? '' : '-$n'}.pdf');
}

Future<void> shareMuhurtaPdf(MuhurtaEvent event, List<MuhurtaWindow> windows, DateTime from, int days, List<Horoscope> people) async {
  final bytes = await blocksToPdf(muhurtaBlocks(event, windows, from, days, people), title: '$appName - nakath');
  await Printing.sharePdf(bytes: bytes, filename: '$appFileSlug-nakath-${event.name}-${_ymd(from)}.pdf');
}
