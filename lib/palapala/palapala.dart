/// Rules engine: turns calculated facts into Sinhala palapala text.
library;

import '../engine/constants.dart';
import '../engine/dasha.dart';
import '../engine/horoscope.dart';
import 'analysis.dart';
import 'areas_si.dart';
import 'texts_si.dart';

export 'analysis.dart' show PalapalaTone, LifeArea;

/// One paragraph of palapala, optionally with a short bold heading.
class PalapalaItem {
  const PalapalaItem(this.text, {this.heading, this.tone});
  final String? heading;
  final String text;

  /// Set for items that are clearly good / mixed / hard (e.g. future periods).
  final PalapalaTone? tone;
}

/// Which tab / filter a section belongs to.
enum PalapalaGroup {
  general('සාමාන්‍ය'),
  education('අධ්‍යාපනය'),
  marriage('විවාහය'),
  career('රැකියාව'),
  finance('ආර්ථිකය'),
  health('සෞඛ්‍යය'),
  grahas('ග්‍රහ තත්ත්වය');

  const PalapalaGroup(this.si);
  final String si;

  static PalapalaGroup of(LifeArea a) => switch (a) {
        LifeArea.education => education,
        LifeArea.marriage => marriage,
        LifeArea.career => career,
        LifeArea.finance => finance,
        LifeArea.health => health,
      };
}

class PalapalaSection {
  const PalapalaSection(
    this.title,
    this.items, {
    this.intro,
    this.group = PalapalaGroup.general,
    this.stars,
  });
  final String title;
  final PalapalaGroup group;

  /// 1..5 overall rating, for life-area sections.
  final int? stars;

  /// Plain-language explanation of what this section is about.
  final String? intro;
  final List<PalapalaItem> items;
}

const _benefics = {Graha.guru, Graha.shukra, Graha.budha, Graha.chandra};
const _upachaya = {3, 6, 10, 11};
const _kendraTrikona = {1, 4, 5, 7, 9, 10};
const _dusthana = {6, 8, 12};

PalapalaTone _tone(GrahaPosition p) {
  final b = p.bhava;
  if (p.uchcha || p.swakshethra) {
    return _dusthana.contains(b) ? PalapalaTone.mixed : PalapalaTone.good;
  }
  if (p.neecha) return PalapalaTone.hard;
  if (_benefics.contains(p.graha)) {
    if (_kendraTrikona.contains(b) || b == 2 || b == 11) return PalapalaTone.good;
    if (_dusthana.contains(b)) return PalapalaTone.hard;
    return PalapalaTone.mixed;
  }
  // Papa graha: good in upachaya (3, 6, 10, 11).
  if (_upachaya.contains(b)) return PalapalaTone.good;
  if (b == 8 || b == 12 || b == 7 || b == 1) return PalapalaTone.hard;
  return PalapalaTone.mixed;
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
    PalapalaTone.good => o.good,
    PalapalaTone.mixed => o.mixed,
    PalapalaTone.hard => o.hard,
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
    PalapalaTone.good => dashaToneGood,
    PalapalaTone.mixed => dashaToneMixed,
    PalapalaTone.hard => dashaToneHard,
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

String _list(Iterable<Graha> gs) => gs.map((g) => g.si).join(', ');

String _stateLine(GrahaState s) =>
    '$labelDignity: ${dignitySi[s.dignity.index]} · $labelStrength: ${strengthSi[s.strength.index]}';

/// Full detail paragraph for one graha: placement, dignity, combustion,
/// lordship, aspects and conjunctions.
String grahaStateText(ChartAnalysis a, GrahaState s) {
  final p = s.position;
  return [
    '${p.graha.si} ${rashiSi[p.rashi]} රාශියේ ${degInRashi(p.longitude)} '
        '(${nakathSi[p.nakath]} නැකත, ${p.pada} පාදය) ${dignitySi[s.dignity.index]} ලෙස සිටී.',
    // Uchcha / swa / neecha / vakri are already explained by grahaBhavaText.
    if (!p.uchcha && !p.swakshethra && !p.neecha) dignityMeaning[s.dignity.index],
    if (s.asta) astaText,
    if (s.lordOf.isNotEmpty)
      lordOfTemplate
          .replaceAll('{houses}', s.lordOf.join(', '))
          .replaceAll('{topics}', s.lordOf.map((n) => bhavaTopic[n - 1]).join('; ')),
    aspectsTemplate.replaceAll('{houses}', s.aspects.join(', ')),
    if (s.conjunct.isNotEmpty) conjunctTemplate.replaceAll('{list}', _list(s.conjunct)),
  ].join(' ');
}

PalapalaSection _areaSection(
  ChartAnalysis an,
  LifeArea area,
  DateTime now,
  Map<Graha, double>? transits,
) {
  final t = areaText[area.name]!;
  final h = an.h;
  final lord = an.of(an.lordOfHouse(area.house));
  final occupants = an.inHouse(area.house);
  final aspecting = an.aspecting(area.house);
  final stars = an.areaStars(area);
  final tone = an.areaTone(area);
  final age = ageAt(h, now);

  String placed(GrahaState s, String template) => template
      .replaceAll('{lord}', s.graha.si)
      .replaceAll('{graha}', s.graha.si)
      .replaceAll('{n}', '${s.bhava}')
      .replaceAll('{rashi}', rashiSi[s.position.rashi])
      .replaceAll('{dignity}', dignitySi[s.dignity.index])
      .replaceAll('{strength}', strengthSi[s.strength.index])
      .replaceAll('{area}', t.name);

  final items = <PalapalaItem>[
    PalapalaItem(
      [
        mainHouseTemplate
            .replaceAll('{area}', t.name)
            .replaceAll('{n}', '${area.house}')
            .replaceAll('{rashi}', rashiSi[an.rashiOfHouse(area.house)])
            .replaceAll('{lord}', lord.graha.si),
        occupants.isEmpty
            ? noOccupants
            : occupantsTemplate.replaceAll('{list}', _list(occupants)),
        if (aspecting.isNotEmpty)
          aspectedByTemplate.replaceAll('{list}', _list(aspecting)),
        if (aspecting.contains(Graha.guru)) guruAspectGood,
      ].join(' '),
      heading: '$labelMainHouse — ${area.house} වන ගෙය',
    ),
    PalapalaItem(
      [
        placed(lord, lordPlacementTemplate),
        dignityMeaning[lord.dignity.index],
        if (lord.bhava == area.house)
          lordInOwnHouse
        else if (dusthana.contains(lord.bhava))
          lordInDusthana
        else if (kendraTrikona.contains(lord.bhava))
          lordInKendra,
        if (lord.asta) astaText,
      ].join(' '),
      heading: '$labelHouseLord — ${lord.graha.si}',
    ),
    for (final k in area.karakas)
      if (k != lord.graha)
        PalapalaItem(
          placed(an.of(k), karakaTemplate),
          heading: '$labelKaraka — ${k.si}',
        ),
    ..._areaSpecific(an, area),
    PalapalaItem(
      '${starsTemplate.replaceAll('{n}', '$stars')} '
      '${switch (tone) { PalapalaTone.good => t.good, PalapalaTone.mixed => t.mixed, PalapalaTone.hard => t.hard }}',
      heading: labelSummary,
      tone: tone,
    ),
  ];

  if (transits != null) {
    final tr = an.transit(area, transits);
    items.add(PalapalaItem(
      [
        transitTemplate
            .replaceAll('{g}', '${tr.guruHouse}')
            .replaceAll('{s}', '${tr.shaniHouse}'),
        if (tr.guruHelps) t.guruTransit,
        if (tr.shaniPresses) t.shaniTransit,
        if (!tr.guruHelps && !tr.shaniPresses) transitNeutral,
      ].join(' '),
      heading: labelNowTransit,
      tone: tr.guruHelps && !tr.shaniPresses
          ? PalapalaTone.good
          : tr.shaniPresses && !tr.guruHelps
              ? PalapalaTone.hard
              : PalapalaTone.mixed,
    ));
  }

  const years = 15;
  var periods = an.areaPeriods(area, now, years: years);
  if (area == LifeArea.marriage) {
    periods = [for (final p in periods) if (ageAt(h, p.antara.end) >= 18) p];
  }
  items.add(PalapalaItem(
    [
      if (periods.isEmpty)
        futureNone
      else
        futureIntroTemplate
            .replaceAll('{years}', '$years')
            .replaceAll('{area}', t.name),
      if (area == LifeArea.education && age >= 25) educationLaterLife,
      if (area == LifeArea.marriage && age >= 28) marriageAlready,
    ].join(' '),
    heading: labelFuture,
  ));
  for (final p in periods) {
    final start = p.antara.start.isBefore(now) ? now : p.antara.start;
    items.add(PalapalaItem(
      '${periodWhyTemplate.replaceAll('{antara}', p.antara.graha.si).replaceAll('{maha}', p.maha.graha.si).replaceAll('{reasons}', p.links.map((l) => linkReasonSi[l.index]).join(', '))} '
      '${switch (p.tone) { PalapalaTone.good => t.periodGood, PalapalaTone.mixed => t.periodMixed, PalapalaTone.hard => t.periodHard }}',
      heading: periodHeadingTemplate
          .replaceAll('{start}', _date(start))
          .replaceAll('{end}', _date(p.antara.end))
          .replaceAll('{maha}', p.maha.graha.si)
          .replaceAll('{antara}', p.antara.graha.si),
      tone: p.tone,
    ));
  }

  items.add(PalapalaItem(t.advice, heading: labelAdvice));

  return PalapalaSection(
    t.title,
    intro: h.lagnaRashi == null ? '${t.intro} $areaFromMoonNote' : t.intro,
    group: PalapalaGroup.of(area),
    stars: stars,
    items,
  );
}

/// Extra points that only apply to one area.
List<PalapalaItem> _areaSpecific(ChartAnalysis an, LifeArea area) {
  final h = an.h;
  String fields(Map<String, String> table, List<Graha> gs) => fieldsTemplate
      .replaceAll('{grahas}', _list(gs.take(2)))
      .replaceAll('{list}', {for (final g in gs.take(2)) ...table[g.name]!.split(', ').take(3)}.join(', '));
  switch (area) {
    case LifeArea.education:
      final gs = {an.lordOfHouse(5), ...an.inHouse(5), Graha.budha}.toList();
      return [PalapalaItem(fields(studyFields, gs), heading: labelFields)];
    case LifeArea.career:
      final gs = {an.lordOfHouse(10), ...an.inHouse(10)}.toList();
      return [PalapalaItem(fields(careerFields, gs), heading: labelFields)];
    case LifeArea.marriage:
      final kuja = an.of(Graha.kuja);
      final froms = <String, int>{
        if (h.lagnaRashi != null) fromLagnaSi: h.lagnaRashi!,
        fromChandraSi: h.of(Graha.chandra).rashi,
      };
      final hit = froms.entries.where((e) => an.kujaDoshaFrom(e.value)).toList();
      final mild = kuja.dignity == Dignity.swa || kuja.dignity == Dignity.uchcha;
      return [
        PalapalaItem(
          [
            if (hit.isEmpty)
              kujaDoshaNo
            else
              kujaDoshaYes
                  .replaceAll('{from}', hit.first.key)
                  .replaceAll('{n}', '${houseFrom(kuja.position.rashi, hit.first.value)}'),
            if (hit.isNotEmpty && mild) kujaDoshaMild,
            porondamHint,
          ].join(' '),
          heading: labelKujaDosha,
          tone: hit.isEmpty || mild ? PalapalaTone.good : PalapalaTone.hard,
        ),
      ];
    case LifeArea.finance:
      final yes = an.lordsConnected(2, 11);
      return [
        PalapalaItem(
          (yes ? dhanaYogaYes : dhanaYogaNo)
              .replaceAll('{l2}', an.lordOfHouse(2).si)
              .replaceAll('{l11}', an.lordOfHouse(11).si),
          heading: labelDhanaYoga,
          tone: yes ? PalapalaTone.good : PalapalaTone.mixed,
        ),
      ];
    case LifeArea.health:
      final l6 = an.of(an.lordOfHouse(6));
      final text = l6.bhava == 1 || l6.bhava == 8
          ? health6InLagna
          : dusthana.contains(l6.bhava)
              ? health6InDusthana
              : health6Other;
      return [
        PalapalaItem(
          healthWatchTemplate
              .replaceAll('{lord}', l6.graha.si)
              .replaceAll('{n}', '${l6.bhava}')
              .replaceAll('{text}', text),
          heading: labelHealthWatch,
        ),
      ];
  }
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

  final an = ChartAnalysis(h);
  for (final area in LifeArea.values) {
    out.add(_areaSection(an, area, now, transits));
  }

  final fromLagna = h.lagnaRashi != null;
  out.add(PalapalaSection(
    fromLagna ? 'ග්‍රහ පිහිටීම හා තත්ත්වය' : 'ග්‍රහ පිහිටීම හා තත්ත්වය (චන්ද්‍රයාගේ සිට)',
    intro: '${fromLagna ? introBhava : introBhavaFromMoon} $introGrahaState',
    group: PalapalaGroup.grahas,
    [
      for (final p in h.grahas)
        PalapalaItem(
          '${grahaBhavaText(p)}\n\n${grahaStateText(an, an.of(p.graha))}',
          heading: '${p.graha.si} — ${p.bhava} වන ගෙය  ·  ${_stateLine(an.of(p.graha))}',
          tone: _tone(p),
        ),
    ],
  ));

  return out;
}
