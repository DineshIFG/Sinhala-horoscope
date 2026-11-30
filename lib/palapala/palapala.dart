/// Rules engine: turns calculated facts into Sinhala palapala text.
library;

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/horoscope.dart';
import 'texts_si.dart';

class PalapalaSection {
  const PalapalaSection(this.title, this.paragraphs);
  final String title;
  final List<String> paragraphs;
}

const _benefics = {Graha.guru, Graha.shukra, Graha.budha, Graha.chandra};
const _upachaya = {3, 6, 10, 11};
const _kendraTrikona = {1, 4, 5, 7, 9, 10};
const _dusthana = {6, 8, 12};

String _outcome(GrahaPosition p) {
  final b = p.bhava;
  if (p.uchcha || p.swakshethra) {
    return _dusthana.contains(b) ? outcomeMixed : outcomeGood;
  }
  if (p.neecha) return outcomeHard;
  if (_benefics.contains(p.graha)) {
    if (_kendraTrikona.contains(b) || b == 2 || b == 11) return outcomeGood;
    if (_dusthana.contains(b)) return outcomeHard;
    return outcomeMixed;
  }
  // Papa graha: good in upachaya (3, 6, 10, 11).
  if (_upachaya.contains(b)) return outcomeGood;
  if (b == 8 || b == 12 || b == 7 || b == 1) return outcomeHard;
  return outcomeMixed;
}

String grahaBhavaText(GrahaPosition p) {
  final parts = <String>[
    '${p.graha.si} ${p.bhava} වන භාවයේ (${bhavaTopic[p.bhava - 1]}) '
        '${rashiSi[p.rashi]} රාශියේ සිටී. '
        '${grahaKaraka[p.graha.name]} පිළිබඳ බලපෑම මෙම ක්ෂේත්‍රයට ලැබේ.',
  ];
  if (p.uchcha) parts.add(strengthUchcha);
  if (p.swakshethra) parts.add(strengthSwa);
  if (p.neecha) parts.add(strengthNeecha);
  if (p.vakri) parts.add(strengthVakri);
  parts.add(_outcome(p));
  return parts.join(' ');
}

String antaraText(DashaPeriod maha, DashaPeriod antara) => antaraTemplate
    .replaceAll('{maha}', maha.graha.si)
    .replaceAll('{antara}', antara.graha.si)
    .replaceAll('{karaka}', grahaKaraka[antara.graha.name]!);

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// [transits]: current sidereal positions (from currentPositions()).
List<PalapalaSection> buildPalapala(
  Horoscope h, {
  required DateTime now,
  Map<Graha, double>? transits,
}) {
  final out = <PalapalaSection>[];

  if (h.lagnaRashi != null) {
    out.add(PalapalaSection('ලග්න පලාපල', [lagnaText[h.lagnaRashi!]]));
  }

  out.add(PalapalaSection('උපන් නැකත', [
    '${nakathSi[h.janmaNakath]} නැකත, ${h.janmaPada} වන පාදය. '
        'චන්ද්‍ර රාශිය ${rashiSi[h.of(Graha.chandra).rashi]}.',
    nakathText[h.janmaNakath],
  ]));

  final maha = h.mahaAt(now);
  final antara = h.antaraAt(now);
  if (maha != null) {
    out.add(PalapalaSection('දැන් ගෙවෙන දශාව', [
      '${maha.graha.si} මහ දශාව (${_date(maha.start)} සිට ${_date(maha.end)} දක්වා).',
      dashaText[maha.graha.name]!,
      if (antara != null)
        '${antaraText(maha, antara)} (${_date(antara.start)} සිට ${_date(antara.end)} දක්වා)',
    ]));
  }

  if (transits != null) {
    final moonRashi = h.of(Graha.chandra).rashi;
    int from(Graha g) => (rashiOf(transits[g]!) - moonRashi + 12) % 12 + 1;
    final s = from(Graha.shani);
    final j = from(Graha.guru);
    final shani = switch (s) {
      12 || 1 || 2 => shaniErashtaka,
      4 => shaniArdhashtaka,
      8 => shaniAshtama,
      3 || 6 || 11 => shaniGood,
      _ => shaniNeutral,
    };
    final guru = {2, 5, 7, 9, 11}.contains(j) ? guruGood : guruNeutral;
    out.add(PalapalaSection('දැනට ග්‍රහ ගමන් (ගෝචර)', [
      'දැන් ශනි ${rashiSi[rashiOf(transits[Graha.shani]!)]} රාශියේ ($s වන ස්ථානය), '
          'ගුරු ${rashiSi[rashiOf(transits[Graha.guru]!)]} රාශියේ ($j වන ස්ථානය).',
      shani,
      guru,
    ]));
  }

  out.add(PalapalaSection(
    h.lagnaRashi != null ? 'ග්‍රහයන් භාව අනුව' : 'ග්‍රහයන් චන්ද්‍රයාගේ සිට භාව අනුව',
    [for (final p in h.grahas) grahaBhavaText(p)],
  ));

  return out;
}
