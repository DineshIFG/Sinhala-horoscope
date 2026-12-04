/// Rules engine: turns calculated facts into Sinhala palapala text.
library;

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/horoscope.dart';
import 'texts_si.dart';

/// One paragraph of palapala, optionally with a short bold heading.
class PalapalaItem {
  const PalapalaItem(this.text, {this.heading});
  final String? heading;
  final String text;
}

class PalapalaSection {
  const PalapalaSection(this.title, this.items, {this.intro});
  final String title;

  /// Plain-language explanation of what this section is about.
  final String? intro;
  final List<PalapalaItem> items;
}

enum _Tone { good, mixed, hard }

const _benefics = {Graha.guru, Graha.shukra, Graha.budha, Graha.chandra};
const _upachaya = {3, 6, 10, 11};
const _kendraTrikona = {1, 4, 5, 7, 9, 10};
const _dusthana = {6, 8, 12};

_Tone _tone(GrahaPosition p) {
  final b = p.bhava;
  if (p.uchcha || p.swakshethra) {
    return _dusthana.contains(b) ? _Tone.mixed : _Tone.good;
  }
  if (p.neecha) return _Tone.hard;
  if (_benefics.contains(p.graha)) {
    if (_kendraTrikona.contains(b) || b == 2 || b == 11) return _Tone.good;
    if (_dusthana.contains(b)) return _Tone.hard;
    return _Tone.mixed;
  }
  // Papa graha: good in upachaya (3, 6, 10, 11).
  if (_upachaya.contains(b)) return _Tone.good;
  if (b == 8 || b == 12 || b == 7 || b == 1) return _Tone.hard;
  return _Tone.mixed;
}

List<String> _strengthTexts(GrahaPosition p) => [
      if (p.uchcha) strengthUchcha,
      if (p.swakshethra) strengthSwa,
      if (p.neecha) strengthNeecha,
      if (p.vakri) strengthVakri,
    ];

String grahaBhavaText(GrahaPosition p) {
  final o = bhavaOutcome[p.bhava - 1];
  final result = switch (_tone(p)) {
    _Tone.good => o.good,
    _Tone.mixed => o.mixed,
    _Tone.hard => o.hard,
  };
  return [
    grahaInBhavaTemplate
        .replaceAll('{graha}', p.graha.si)
        .replaceAll('{n}', '${p.bhava}')
        .replaceAll('{rashi}', rashiSi[p.rashi])
        .replaceAll('{topic}', bhavaTopic[p.bhava - 1]),
    grahaNature[p.graha.name]!,
    ..._strengthTexts(p),
    result,
  ].join(' ');
}

String antaraText(DashaPeriod maha, DashaPeriod antara) => [
      antaraTemplate
          .replaceAll('{maha}', maha.graha.si)
          .replaceAll('{antara}', antara.graha.si),
      antaraEffect[antara.graha.name]!,
    ].join(' ');

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

PalapalaSection _lagnaSection(int rashi) {
  final l = lagnaText[rashi];
  return PalapalaSection(
    'ලග්න පලාපල — ${rashiSi[rashi]} ලග්නය',
    intro: introLagna,
    [
      PalapalaItem(l.nature, heading: labelNature),
      PalapalaItem(l.strengths, heading: labelStrengths),
      PalapalaItem(l.care, heading: labelCare),
      PalapalaItem(l.career, heading: labelCareer),
      PalapalaItem(l.love, heading: labelLove),
      PalapalaItem(l.health, heading: labelHealth),
      PalapalaItem(l.advice, heading: labelAdvice),
    ],
  );
}

PalapalaSection _dashaSection(
  Horoscope h,
  DashaPeriod maha,
  DashaPeriod? antara,
) {
  final d = dashaText[maha.graha.name]!;
  final p = h.of(maha.graha);
  final placement = dashaPlacementTemplate
      .replaceAll('{graha}', maha.graha.si)
      .replaceAll('{n}', '${p.bhava}')
      .replaceAll('{topic}', bhavaTopic[p.bhava - 1]);
  final tone = switch (_tone(p)) {
    _Tone.good => dashaToneGood,
    _Tone.mixed => dashaToneMixed,
    _Tone.hard => dashaToneHard,
  };
  return PalapalaSection(
    'දැන් ගෙවෙන දශාව — ${maha.graha.si} මහ දශාව',
    intro: introDasha,
    [
      PalapalaItem(
        '${_date(maha.start)} සිට ${_date(maha.end)} දක්වා. ${d.nature}',
      ),
      PalapalaItem('$placement $tone', heading: 'ඔබේ කේන්දරයට අනුව'),
      PalapalaItem(d.good, heading: labelGood),
      PalapalaItem(d.care, heading: labelCare),
      PalapalaItem(d.advice, heading: labelTodo),
      if (antara != null)
        PalapalaItem(
          '${antaraText(maha, antara)} '
          '(${_date(antara.start)} සිට ${_date(antara.end)} දක්වා)',
          heading: '${antara.graha.si} අතුරු දශාව',
        ),
    ],
  );
}

PalapalaSection _gocharaSection(Horoscope h, Map<Graha, double> transits) {
  final moonRashi = h.of(Graha.chandra).rashi;
  int from(Graha g) => (rashiOf(transits[g]!) - moonRashi + 12) % 12 + 1;
  final s = from(Graha.shani);
  final j = from(Graha.guru);
  final shani = switch (s) {
    12 => '$shaniErashtaka $shaniErashtakaPhase1',
    1 => '$shaniErashtaka $shaniErashtakaPhase2',
    2 => '$shaniErashtaka $shaniErashtakaPhase3',
    4 => shaniArdhashtaka,
    8 => shaniAshtama,
    3 || 6 || 11 => shaniGood,
    _ => shaniNeutral,
  };
  final guru = {2, 5, 7, 9, 11}.contains(j) ? guruGood : guruNeutral;
  return PalapalaSection(
    'දැනට ග්‍රහ ගමන් (ගෝචර)',
    intro: introGochara,
    [
      PalapalaItem(
        'ඔබේ චන්ද්‍ර රාශිය ${rashiSi[moonRashi]}. '
        'දැන් ශනි ${rashiSi[rashiOf(transits[Graha.shani]!)]} රාශියේ (ඔබේ චන්ද්‍ර රාශියේ සිට $s වන ස්ථානයේ) ද, '
        'ගුරු ${rashiSi[rashiOf(transits[Graha.guru]!)]} රාශියේ ($j වන ස්ථානයේ) ද ගමන් කරයි.',
      ),
      PalapalaItem(shani, heading: 'ශනි ගෝචරය'),
      PalapalaItem(guru, heading: 'ගුරු ගෝචරය'),
    ],
  );
}

/// [transits]: current sidereal positions (from currentPositions()).
List<PalapalaSection> buildPalapala(
  Horoscope h, {
  required DateTime now,
  Map<Graha, double>? transits,
}) {
  final out = <PalapalaSection>[];

  if (h.lagnaRashi != null) out.add(_lagnaSection(h.lagnaRashi!));

  final lord = nakathLord(h.janmaNakath).si;
  out.add(PalapalaSection('උපන් නැකත — ${nakathSi[h.janmaNakath]}', intro: introNakath, [
    PalapalaItem(
      '${nakathSi[h.janmaNakath]} නැකත, ${h.janmaPada} වන පාදය. '
      'චන්ද්‍ර රාශිය ${rashiSi[h.of(Graha.chandra).rashi]}.',
    ),
    PalapalaItem(nakathText[h.janmaNakath], heading: labelNature),
    PalapalaItem(nakathLordTemplate.replaceAll('{lord}', lord), heading: 'නැකත් අධිපති'),
  ]));

  final maha = h.mahaAt(now);
  if (maha != null) out.add(_dashaSection(h, maha, h.antaraAt(now)));

  if (transits != null) out.add(_gocharaSection(h, transits));

  final fromLagna = h.lagnaRashi != null;
  out.add(PalapalaSection(
    fromLagna ? 'ග්‍රහයන් භාව අනුව' : 'ග්‍රහයන් චන්ද්‍රයාගේ සිට භාව අනුව',
    intro: fromLagna ? introBhava : introBhavaFromMoon,
    [
      for (final p in h.grahas)
        PalapalaItem(
          grahaBhavaText(p),
          heading: '${p.graha.si} — ${p.bhava} වන ගෙය',
        ),
    ],
  ));

  return out;
}
