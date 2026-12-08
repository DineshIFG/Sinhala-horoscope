/// Apala kalaya: hard periods for a horoscope over the next years.
/// - Shani: Erashtaka (Sade sati, houses 12, 1, 2 from Chandra), Ardhashtaka
///   (4) and Ashtama (8).
/// - Rahu in house 1 or 8 from Chandra.
/// - Kuja in house 8 from Chandra (short).
/// - Dasha apala: antara of the lord of the 6th, 8th or 12th house from the
///   lagna, and dasha sandhi (the last 6 months of a maha dasha).
/// Pure Dart; positions come from a [PositionsAt] function.
///
/// TODO(confirm with an astrologer): which apala to show and how strongly.
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart' show PositionsAt;

enum ApalaKind { shani, rahu, kuja, dasha }

class ApalaPeriod {
  const ApalaPeriod({
    required this.kind,
    required this.name,
    required this.start,
    required this.end,
    required this.advice,
    this.strong = false,
    this.graha,
  });
  final ApalaKind kind;
  final String name;
  final DateTime start, end;
  final String advice;

  /// The heavier kinds (Erashtaka, Ashtama Shani, dasha sandhi).
  final bool strong;

  /// The graha behind it (for the piliyam).
  final Graha? graha;

  bool activeAt(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

int _house(double lon, int moonRashi) => (rashiOf(lon) - moonRashi + 12) % 12 + 1;

String? _shaniName(int house) => switch (house) {
      12 || 1 || 2 => 'ඒරාෂ්ටක ශනි (සාඩේසාති)',
      4 => 'අර්ධාෂ්ටක ශනි',
      8 => 'අෂ්ටම ශනි',
      _ => null,
    };

const _shaniAdvice = 'වැඩ බර, ප්‍රමාද හා වියදම් වැඩි විය හැක. ඉවසීමෙන්, ණය අඩු කරගෙන, '
    'සෞඛ්‍යය ගැන සැලකිලිමත්ව කටයුතු කරන්න. ශනි දෙවියන්ට පින් දීම හා සෙනසුරාදා දන් දීම සිරිතයි.';
const _rahuAdvice = 'අනපේක්ෂිත වෙනස්කම්, රැවටීම් හා නොසන්සුන්තාවය ඇති විය හැක. '
    'ලොකු අවදානම් ගන්නෙ නැතිව, ගිවිසුම් හොඳින් කියවා අත්සන් කරන්න.';
const _kujaAdvice = 'කලහ, තරහ, තුවාල හා හදිසි අනතුරු ගැන ප්‍රවේශම් වන්න. '
    'වාහන පැදවීමේදී හා ගිනි, ආයුධ සමඟ වැඩ කිරීමේදී සැලකිලිමත් වන්න.';
const _dashaAdvice = 'මෙම අන්තර් දශාවේ බාධා, රෝග හෝ වියදම් වැඩි විය හැක. '
    'වැදගත් තීරණ හොඳින් සලකා ගන්න.';
const _sandhiAdvice = 'මහ දශාවක් මාරු වන කාලයයි (දශා සන්ධිය). ජීවිතයේ වෙනස්කම් ඇති විය හැකි නිසා '
    'ලොකු තීරණ, ආයෝජන හා ගමන් ගැන ප්‍රවේශම් වන්න.';

/// Apala periods that touch [from] .. [from] + [years].
List<ApalaPeriod> apalaPeriods(Horoscope h, DateTime from, PositionsAt pos, {int years = 3}) {
  final moon = h.of(Graha.chandra).rashi;
  final end = DateTime.utc(from.year + years, from.month, from.day);
  final out = <ApalaPeriod>[];

  // ---- transits: scan every 2 days and join days with the same state.
  final open = <Graha, (String, DateTime)>{};
  void close(Graha g, DateTime t) {
    final o = open.remove(g);
    if (o == null) return;
    final (name, start) = o;
    out.add(switch (g) {
      Graha.shani => ApalaPeriod(
          kind: ApalaKind.shani, name: name, start: start, end: t, advice: _shaniAdvice,
          strong: !name.startsWith('අර්ධ'), graha: Graha.shani),
      Graha.rahu => ApalaPeriod(kind: ApalaKind.rahu, name: name, start: start, end: t, advice: _rahuAdvice, graha: Graha.rahu),
      _ => ApalaPeriod(kind: ApalaKind.kuja, name: name, start: start, end: t, advice: _kujaAdvice, graha: Graha.kuja),
    });
  }

  for (var t = DateTime.utc(from.year, from.month, from.day); t.isBefore(end); t = t.add(const Duration(days: 2))) {
    final p = pos(t);
    final names = <Graha, String?>{
      Graha.shani: _shaniName(_house(p[Graha.shani]!, moon)),
      Graha.rahu: {1, 8}.contains(_house(p[Graha.rahu]!, moon))
          ? 'රාහු අපලය (චන්ද්‍රයාගෙන් ${_house(p[Graha.rahu]!, moon)} වන තැන)'
          : null,
      Graha.kuja: _house(p[Graha.kuja]!, moon) == 8 ? 'අෂ්ටම කුජ' : null,
    };
    for (final g in names.keys) {
      final n = names[g];
      final cur = open[g];
      if (cur != null && cur.$1 != n) close(g, t);
      if (n != null && !open.containsKey(g)) open[g] = (n, t);
    }
  }
  for (final g in open.keys.toList()) {
    close(g, end);
  }

  // ---- dasha apala.
  final first = h.firstHouseRashi;
  final dushthanaLords = {for (final b in [6, 8, 12]) rashiLord[(first + b - 1) % 12]};
  for (final m in h.dasha) {
    if (m.end.isBefore(from) || m.start.isAfter(end)) continue;
    final sandhiStart = m.end.subtract(const Duration(days: 182));
    if (m.end.isAfter(from) && sandhiStart.isBefore(end) && m != h.dasha.last) {
      out.add(ApalaPeriod(
          kind: ApalaKind.dasha,
          name: 'දශා සන්ධිය (${m.graha.si} → ඊළඟ මහ දශාව)',
          start: sandhiStart,
          end: m.end,
          advice: _sandhiAdvice,
          strong: true,
          graha: m.graha));
    }
    for (final a in m.antara) {
      if (a.end.isBefore(from) || a.start.isAfter(end)) continue;
      if (dushthanaLords.contains(a.graha) && a.graha != m.graha) {
        out.add(ApalaPeriod(
            kind: ApalaKind.dasha,
            name: '${m.graha.si} මහ දශාවේ ${a.graha.si} අන්තර් දශාව',
            start: a.start,
            end: a.end,
            advice: _dashaAdvice,
            graha: a.graha));
      }
    }
  }

  out.sort((a, b) => a.start.compareTo(b.start));
  return out;
}
