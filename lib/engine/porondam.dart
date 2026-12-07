/// Porondam (horoscope matching) the way it is usually done in Sri Lanka:
/// the 10 main porondam ("dasa porondam") plus extra checks, each marked
/// good / average / not good, and a separate papa (malefic) comparison.
///
/// Everything is computed from the Chandra nakatha and rashi of the bride
/// and groom (and, for papa, the full chart). Pure Dart, no Flutter.
///
/// TODO(confirm with an astrologer): the tables below follow the common
/// South Indian / Sri Lankan porondam tables. Local astrologers differ on a
/// few rules (stree deergha limit, rashi counts, papa weights).
library;

import 'birth_details.dart';
import 'constants.dart';
import 'horoscope.dart';

enum PorondamStatus { good, average, bad }

class PorondamItem {
  const PorondamItem({
    required this.key,
    required this.name,
    required this.status,
    required this.detail,
    required this.major,
    this.critical = false,
  });

  /// Stable id, e.g. 'rajju'.
  final String key;

  /// Sinhala name.
  final String name;
  final PorondamStatus status;

  /// Short Sinhala explanation of why.
  final String detail;

  /// One of the 10 main porondam.
  final bool major;

  /// A "bad" result here is serious on its own (rajju, vedha, nadi).
  final bool critical;
}

class PorondamResult {
  const PorondamResult({
    required this.items,
    required this.bridePapa,
    required this.groomPapa,
  });

  final List<PorondamItem> items;
  final PapaPoints bridePapa;
  final PapaPoints groomPapa;

  List<PorondamItem> get major => items.where((i) => i.major).toList();
  List<PorondamItem> get extra => items.where((i) => !i.major).toList();

  /// Main porondam not marked "bad" (out of 10).
  int get majorOk => major.where((i) => i.status != PorondamStatus.bad).length;

  /// All porondam marked good.
  int get goodCount => items.where((i) => i.status == PorondamStatus.good).length;

  /// Porondam that agree (good or average), out of [items].length (20).
  int get score => items.where((i) => i.status != PorondamStatus.bad).length;

  /// Critical porondam that failed (rajju, vedha, nadi).
  List<PorondamItem> get criticalFails => items
      .where((i) => i.critical && i.status == PorondamStatus.bad)
      .toList();

  /// Simple overall verdict for the summary card.
  PorondamStatus get overall {
    if (criticalFails.isNotEmpty || majorOk < 5) return PorondamStatus.bad;
    if (majorOk >= 7) return PorondamStatus.good;
    return PorondamStatus.average;
  }
}

// ---------------------------------------------------------------- tables
// Nakath index: 0 Aswida ... 26 Revathi (same order as nakathSi).

enum _Gana { deva, manushya, rakshasa }

const List<_Gana> _gana = [
  _Gana.deva, _Gana.manushya, _Gana.rakshasa, // Aswida, Berana, Kethi
  _Gana.manushya, _Gana.deva, _Gana.manushya, // Rehena, Muwasirasa, Ada
  _Gana.deva, _Gana.deva, _Gana.rakshasa, // Punawasa, Pusha, Aslisa
  _Gana.rakshasa, _Gana.manushya, _Gana.manushya, // Ma, Puwapal, Uthrapal
  _Gana.deva, _Gana.rakshasa, _Gana.deva, // Hatha, Sitha, Saa
  _Gana.rakshasa, _Gana.deva, _Gana.rakshasa, // Wisa, Anura, Deta
  _Gana.rakshasa, _Gana.manushya, _Gana.manushya, // Mula, Puwasala, Uthrasala
  _Gana.deva, _Gana.rakshasa, _Gana.rakshasa, // Suwana, Denata, Siyawasa
  _Gana.manushya, _Gana.manushya, _Gana.deva, // Puwaputupa, Uthraputupa, Revathi
];

const Map<_Gana, String> _ganaSi = {
  _Gana.deva: 'දේව',
  _Gana.manushya: 'මනුෂ්‍ය',
  _Gana.rakshasa: 'රාක්ෂ',
};

enum _Yoni { ashwa, gaja, mesha, sarpa, shwana, marjara, mushika, gow, mahisha, vyaghra, mruga, vanara, nakula, simha }

const List<_Yoni> _yoni = [
  _Yoni.ashwa, _Yoni.gaja, _Yoni.mesha, _Yoni.sarpa, _Yoni.sarpa, _Yoni.shwana,
  _Yoni.marjara, _Yoni.mesha, _Yoni.marjara, _Yoni.mushika, _Yoni.mushika,
  _Yoni.gow, _Yoni.mahisha, _Yoni.vyaghra, _Yoni.mahisha, _Yoni.vyaghra,
  _Yoni.mruga, _Yoni.mruga, _Yoni.shwana, _Yoni.vanara, _Yoni.nakula,
  _Yoni.vanara, _Yoni.simha, _Yoni.ashwa, _Yoni.simha, _Yoni.gow, _Yoni.gaja,
];

const Map<_Yoni, String> _yoniSi = {
  _Yoni.ashwa: 'අශ්ව',
  _Yoni.gaja: 'ඇත්',
  _Yoni.mesha: 'එළු',
  _Yoni.sarpa: 'සර්ප',
  _Yoni.shwana: 'බලු',
  _Yoni.marjara: 'බළල්',
  _Yoni.mushika: 'මී',
  _Yoni.gow: 'ගව',
  _Yoni.mahisha: 'මහිෂ',
  _Yoni.vyaghra: 'ව්‍යාඝ්‍ර',
  _Yoni.mruga: 'මුව',
  _Yoni.vanara: 'වානර',
  _Yoni.nakula: 'මුගටි',
  _Yoni.simha: 'සිංහ',
};

const List<Set<_Yoni>> _yoniEnemies = [
  {_Yoni.ashwa, _Yoni.mahisha},
  {_Yoni.gaja, _Yoni.simha},
  {_Yoni.mesha, _Yoni.vanara},
  {_Yoni.sarpa, _Yoni.nakula},
  {_Yoni.shwana, _Yoni.mruga},
  {_Yoni.marjara, _Yoni.mushika},
  {_Yoni.gow, _Yoni.vyaghra},
];

/// Rajju: 0 pada, 1 kati, 2 nabhi, 3 kantha, 4 shiro.
const List<int> _rajju = [
  0, 1, 2, 3, 4, 3, 2, 1, 0, //
  0, 1, 2, 3, 4, 3, 2, 1, 0, //
  0, 1, 2, 3, 4, 3, 2, 1, 0,
];
const List<String> _rajjuSi = ['පාද', 'කටි', 'නාභි', 'කණ්ඨ', 'ශිරෝ'];

/// Vedha pairs (index pairs that "pierce" each other).
const List<Set<int>> _vedha = [
  {0, 17}, {1, 16}, {2, 15}, {3, 14}, {5, 21}, {6, 20}, {7, 19}, {8, 18},
  {9, 26}, {10, 25}, {11, 24}, {12, 23}, {4, 13}, {13, 22}, {4, 22},
];

/// Nadi: 0 adi (vata), 1 madhya (pitta), 2 antya (kapha).
const List<int> _nadi = [
  0, 1, 2, 2, 1, 0, 0, 1, 2, //
  2, 1, 0, 0, 1, 2, 2, 1, 0, //
  0, 1, 2, 2, 1, 0, 0, 1, 2,
];
const List<String> _nadiSi = ['ආදි', 'මධ්‍ය', 'අන්ත්‍ය'];

/// Vashya rashi: for each rashi, the rashis under its influence.
const List<Set<int>> _vashya = [
  {4, 7}, // Mesha: Simha, Vrischika
  {3, 6}, // Vrishabha: Kataka, Thula
  {5}, // Mithuna: Kanya
  {7, 8}, // Kataka: Vrischika, Dhanu
  {6}, // Simha: Thula
  {2, 11}, // Kanya: Mithuna, Meena
  {5, 9}, // Thula: Kanya, Makara
  {3}, // Vrischika: Kataka
  {11}, // Dhanu: Meena
  {0, 10}, // Makara: Mesha, Kumbha
  {0}, // Kumbha: Mesha
  {9}, // Meena: Makara
];

/// Varna by rashi: 3 brahmana, 2 kshatriya, 1 vaishya, 0 shudra.
const List<int> _varna = [2, 1, 0, 3, 2, 1, 0, 3, 2, 1, 0, 3];
const List<String> _varnaSi = ['ශුද්‍ර', 'වෛශ්‍ය', 'ක්ෂත්‍රිය', 'බ්‍රාහ්මණ'];

/// Gothra: the 7 rishi repeat over the 28 nakath (with Abhijith after
/// Uthrasala).
const List<String> _gothraSi = [
  'මරීචි', 'වසිෂ්ඨ', 'අංගිරස', 'අත්‍රි', 'පුලස්ත්‍ය', 'පුලහ', 'ක්‍රතු',
];
int _gothraOf(int nakath) => (nakath <= 20 ? nakath : nakath + 1) % 7;

int _rel(Graha a, Graha b) => a == b ? 1 : (grahaFriendship[a]?[b] ?? 0);

/// Weekday lords, index = DateTime.weekday (1 Monday .. 7 Sunday).
const List<Graha> _dayLord = [
  Graha.ravi, // unused 0
  Graha.chandra, Graha.kuja, Graha.budha, Graha.guru, Graha.shukra,
  Graha.shani, Graha.ravi,
];
const List<String> _daySi = [
  '', 'සඳුදා', 'අඟහරුවාදා', 'බදාදා', 'බ්‍රහස්පතින්දා', 'සිකුරාදා', 'සෙනසුරාදා', 'ඉරිදා',
];


// The tables below for vruksha, pakshi, bhootha, linga and ayush are
// provisional: they follow commonly published Sri Lankan porondam tables
// and still need an astrologer's check.

/// Vruksha: nakath whose tree is a kiri gaha (milky tree). Others are
/// hard trees.
const Set<int> _kiriVruksha = {7, 8, 9, 10, 11, 17, 18, 20, 21, 24, 26};

/// Pakshi and bhootha go in the same five groups:
/// Aswida-Muwasirasa, Ada-Puwapal, Uthrapal-Wisa, Anura-Suwana, Denata-Revathi.
int _group5(int n) => n <= 4 ? 0 : n <= 10 ? 1 : n <= 15 ? 2 : n <= 21 ? 3 : 4;
const List<String> _pakshiSi = ['ගිජු', 'බකමූණු', 'කපුටු', 'කුකුළු', 'මොණර'];
const List<String> _bhoothaSi = ['පඨවි', 'ආපෝ', 'තේජෝ', 'වායෝ', 'ආකාශ'];

/// Linga: 0 male, 1 female, 2 napunsaka.
const List<int> _linga = [
  0, 0, 1, 0, 2, 0, 0, 0, 1, // Aswida .. Aslisa
  0, 1, 1, 1, 0, 0, 1, 1, 0, // Ma .. Deta
  2, 1, 1, 0, 1, 2, 0, 0, 1, // Mula .. Revathi
];
const List<String> _lingaSi = ['පුරුෂ', 'ස්ත්‍රී', 'නපුංසක'];

/// Nakath index on the 28-nakath wheel (Abhijith after Uthrasala).
int _n28(int n) => n <= 20 ? n : n + 1;

// ---------------------------------------------------------------- papa

/// Papa (malefic) points: Kuja, Shani, Ravi, Rahu, Ketu in bhava
/// 1, 2, 4, 7, 8 or 12 counted from lagna, Chandra and Shukra.
class PapaPoints {
  const PapaPoints({required this.fromLagna, required this.fromChandra, required this.fromShukra});
  final int? fromLagna;
  final int fromChandra;
  final int fromShukra;
  int get total => (fromLagna ?? 0) + fromChandra + fromShukra;
}

const _papaGrahas = [Graha.kuja, Graha.shani, Graha.ravi, Graha.rahu, Graha.ketu];
const _papaHouses = {1, 2, 4, 7, 8, 12};

int _papaFrom(Horoscope h, int firstRashi) {
  var n = 0;
  for (final g in _papaGrahas) {
    final house = (h.of(g).rashi - firstRashi + 12) % 12 + 1;
    if (_papaHouses.contains(house)) n++;
  }
  return n;
}

PapaPoints papaPoints(Horoscope h) => PapaPoints(
      fromLagna: h.lagnaRashi == null ? null : _papaFrom(h, h.lagnaRashi!),
      fromChandra: _papaFrom(h, h.of(Graha.chandra).rashi),
      fromShukra: _papaFrom(h, h.of(Graha.shukra).rashi),
    );

/// Weekday of birth the Sri Lankan way: the day starts at sunrise, so a
/// birth before sunrise counts as the previous day.
int birthWeekday(BirthInput i) => sinhalaWeekday(i);

// ---------------------------------------------------------------- main

/// Count from [from] to [to] inclusive, 1..[n].
int _count(int from, int to, int n) => (to - from + n) % n + 1;

PorondamResult matchPorondam({required Horoscope bride, required Horoscope groom}) {
  final bn = bride.janmaNakath, gn = groom.janmaNakath;
  final br = bride.of(Graha.chandra).rashi, gr = groom.of(Graha.chandra).rashi;
  final c = _count(bn, gn, 27); // groom's nakath counted from bride's
  final rc = _count(br, gr, 12); // groom's rashi counted from bride's
  final items = <PorondamItem>[];

  void add(String key, String name, PorondamStatus s, String detail,
      {bool major = true, bool critical = false}) {
    items.add(PorondamItem(
        key: key, name: name, status: s, detail: detail, major: major, critical: critical));
  }

  // 1. Nakath (dina / thara): count mod 9.
  {
    final r = c % 9;
    final s = c == 1
        ? PorondamStatus.average
        : ({0, 2, 4, 6, 8}.contains(r) ? PorondamStatus.good : PorondamStatus.bad);
    add('nakath', 'නැකැත් පොරොන්දම', s,
        'මනාලියගේ නැකතේ සිට මනාලයාගේ නැකතට ගණන $c යි (9න් බෙදූ ඉතිරිය $r).');
  }

  // 2. Gana.
  {
    final a = _gana[bn], b = _gana[gn];
    final s = a == b
        ? PorondamStatus.good
        : (a == _Gana.rakshasa || b == _Gana.rakshasa)
            ? PorondamStatus.bad
            : PorondamStatus.average;
    add('gana', 'ගණ පොරොන්දම', s,
        'මනාලිය ${_ganaSi[a]} ගණය, මනාලයා ${_ganaSi[b]} ගණය.');
  }

  // 3. Mahendra.
  add(
      'mahendra',
      'මහේන්ද්‍ර පොරොන්දම',
      {4, 7, 10, 13, 16, 19, 22, 25}.contains(c) ? PorondamStatus.good : PorondamStatus.bad,
      'ගණන $c යි. 4, 7, 10, 13, 16, 19, 22, 25 නම් හොඳයි.');

  // 4. Stree deergha.
  add(
      'stree_deergha',
      'ස්ත්‍රී දීර්ඝ පොරොන්දම',
      c > 13 ? PorondamStatus.good : (c > 7 ? PorondamStatus.average : PorondamStatus.bad),
      'ගණන $c යි. 13ට වැඩි නම් හොඳයි.');

  // 5. Yoni.
  {
    final a = _yoni[bn], b = _yoni[gn];
    final enemy = _yoniEnemies.any((p) => p.contains(a) && p.contains(b) && a != b);
    final s = a == b ? PorondamStatus.good : (enemy ? PorondamStatus.bad : PorondamStatus.average);
    add('yoni', 'යෝනි පොරොන්දම', s,
        'මනාලිය ${_yoniSi[a]} යෝනිය, මනාලයා ${_yoniSi[b]} යෝනිය${enemy ? ' (සතුරු)' : ''}.');
  }

  // 6. Rashi.
  add(
      'rashi',
      'රාශි පොරොන්දම',
      {2, 6, 8, 12}.contains(rc) ? PorondamStatus.bad : PorondamStatus.good,
      'මනාලියගේ රාශියේ සිට මනාලයාගේ රාශියට $rc වැනි රාශිය. 2, 6, 8, 12 නොගැලපේ.');

  // 7. Rashyadhipathi.
  {
    final la = rashiLord[br], lb = rashiLord[gr];
    final x = _rel(la, lb), y = _rel(lb, la);
    final s = (x < 0 || y < 0)
        ? PorondamStatus.bad
        : (x > 0 && y > 0 ? PorondamStatus.good : PorondamStatus.average);
    add('rashyadhipathi', 'රාශ්‍යාධිපති පොරොන්දම', s,
        'රාශි අධිපතීන් ${la.si} සහ ${lb.si}.');
  }

  // 8. Vashya.
  {
    final ok = br == gr || _vashya[br].contains(gr) || _vashya[gr].contains(br);
    add('vashya', 'වශ්‍ය පොරොන්දම', ok ? PorondamStatus.good : PorondamStatus.bad,
        ok ? 'රාශි දෙක එකිනෙකට වශ්‍යයි.' : 'රාශි දෙක වශ්‍ය නැත.');
  }

  // 9. Rajju.
  {
    final same = _rajju[bn] == _rajju[gn];
    add('rajju', 'රජ්ජු පොරොන්දම', same ? PorondamStatus.bad : PorondamStatus.good,
        'මනාලිය ${_rajjuSi[_rajju[bn]]} රජ්ජු, මනාලයා ${_rajjuSi[_rajju[gn]]} රජ්ජු.'
        '${same ? ' එකම රජ්ජුව නිසා නොගැලපේ.' : ''}',
        critical: true);
  }

  // 10. Vedha.
  {
    final v = _vedha.any((p) => p.contains(bn) && p.contains(gn) && bn != gn);
    add('vedha', 'වේධ පොරොන්දම', v ? PorondamStatus.bad : PorondamStatus.good,
        v ? 'නැකැත් දෙක එකිනෙක වේධ වේ.' : 'වේධ දෝෂයක් නැත.',
        critical: true);
  }

  // ---- extra porondam
  {
    final a = _varna[br], b = _varna[gr];
    add('varna', 'වර්ණ පොරොන්දම', b >= a ? PorondamStatus.good : PorondamStatus.bad,
        'මනාලිය ${_varnaSi[a]}, මනාලයා ${_varnaSi[b]} වර්ණය.',
        major: false);
  }
  {
    final same = _nadi[bn] == _nadi[gn];
    add('nadi', 'නාඩි පොරොන්දම', same ? PorondamStatus.bad : PorondamStatus.good,
        'මනාලිය ${_nadiSi[_nadi[bn]]} නාඩි, මනාලයා ${_nadiSi[_nadi[gn]]} නාඩි.',
        major: false, critical: true);
  }
  {
    final a = _gothraOf(bn), b = _gothraOf(gn);
    add('gothra', 'ගෝත්‍ර පොරොන්දම', a == b ? PorondamStatus.bad : PorondamStatus.good,
        'මනාලිය ${_gothraSi[a]}, මනාලයා ${_gothraSi[b]} ගෝත්‍රය.',
        major: false);
  }
  {
    final da = birthWeekday(bride.input), db = birthWeekday(groom.input);
    final la = _dayLord[da], lb = _dayLord[db];
    final x = _rel(la, lb), y = _rel(lb, la);
    final s = (x < 0 || y < 0)
        ? PorondamStatus.bad
        : (x > 0 && y > 0 ? PorondamStatus.good : PorondamStatus.average);
    add('dina', 'දින පොරොන්දම', s,
        'මනාලිය ${_daySi[da]}, මනාලයා ${_daySi[db]} උපන්නේ.',
        major: false);
  }

  // Vruksha.
  {
    final a = _kiriVruksha.contains(bn), b = _kiriVruksha.contains(gn);
    final s = a ? PorondamStatus.good : (b ? PorondamStatus.average : PorondamStatus.bad);
    String t(bool k) => k ? 'කිරි ගස්' : 'අරටු ගස්';
    add('vruksha', 'වෘක්ෂ පොරොන්දම', s, 'මනාලිය ${t(a)}, මනාලයා ${t(b)} නැකතක.',
        major: false);
  }
  // Ayush (28-nakath count).
  {
    final d0 = (_n28(bn) - _n28(gn)).abs();
    final d = (d0 <= 14 ? d0 : 28 - d0) + 1; // 1..15
    final s = d <= 2 || d >= 11
        ? PorondamStatus.good
        : (d >= 6 ? PorondamStatus.average : PorondamStatus.bad);
    add('ayush', 'ආයුෂ පොරොන්දම', s, 'නැකැත් දෙක අතර දුර (නැකැත් 28 ක්‍රමයට) $d යි.',
        major: false);
  }
  // Pakshi.
  {
    final a = _group5(bn), b = _group5(gn);
    // Owl (1) is the enemy of every other bird; eagle (0) of cock (3) and peacock (4).
    final enemy = a != b && (a == 1 || b == 1 || (a == 0 && b >= 3) || (b == 0 && a >= 3));
    final s = a == b
        ? PorondamStatus.good
        : enemy
            ? PorondamStatus.bad
            : (a == 0 && b == 2 ? PorondamStatus.average : PorondamStatus.good);
    add('pakshi', 'පක්ෂි පොරොන්දම', s,
        'මනාලිය ${_pakshiSi[a]}, මනාලයා ${_pakshiSi[b]} පක්ෂියා${enemy ? ' (සතුරු)' : ''}.',
        major: false);
  }
  // Bhootha.
  {
    final a = _group5(bn), b = _group5(gn);
    final opposed = {a, b}.containsAll({1, 2}); // apo (water) and thejo (fire)
    final s = a == b
        ? PorondamStatus.good
        : (opposed ? PorondamStatus.bad : PorondamStatus.average);
    add('bhootha', 'භූත පොරොන්දම', s,
        'මනාලිය ${_bhoothaSi[a]}, මනාලයා ${_bhoothaSi[b]} භූතය.',
        major: false);
  }
  // Linga.
  {
    final a = _linga[bn], b = _linga[gn];
    final PorondamStatus s;
    if ((a == 1 && b == 0) || (a == 1 && b == 1) || (a == 2 && b == 1)) {
      s = PorondamStatus.good;
    } else if (a == 1 && b == 2) {
      s = PorondamStatus.average;
    } else {
      s = PorondamStatus.bad;
    }
    add('linga', 'ලිංග පොරොන්දම', s,
        'මනාලිය ${_lingaSi[a]}, මනාලයා ${_lingaSi[b]} නැකතක.',
        major: false);
  }

  final bp = papaPoints(bride), gp = papaPoints(groom);
  {
    final d = gp.total - bp.total;
    final s = d >= 0 ? PorondamStatus.good : (d >= -1 ? PorondamStatus.average : PorondamStatus.bad);
    add('papa', 'පාප / ග්‍රහ පොරොන්දම', s,
        'පාප ලකුණු: මනාලිය ${bp.total}, මනාලයා ${gp.total}. '
        'මනාලයාගේ පාපය සමාන හෝ වැඩි නම් හොඳයි.',
        major: false);
  }

  return PorondamResult(items: items, bridePapa: bp, groomPapa: gp);
}
