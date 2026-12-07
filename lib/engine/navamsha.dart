/// Navamsha (D9): each rashi split in 9 parts of 3°20'. The navamsha rashi
/// of a longitude is floor(longitude * 9 / 30) mod 12, which is the same as
/// the rashi of (longitude * 9) mod 360. Pure Dart.
library;

import 'constants.dart';
import 'horoscope.dart';

double navamshaLongitude(double lon) => norm360(lon * 9);
int navamshaRashi(double lon) => rashiOf(navamshaLongitude(lon));

/// The navamsha chart as a [Horoscope], so the same kendaraya drawing can be
/// used. Only rashi (not degrees) are meaningful in it.
Horoscope navamshaOf(Horoscope h) {
  final lagna = h.lagnaLongitude == null ? null : navamshaLongitude(h.lagnaLongitude!);
  final moonD9 = navamshaRashi(h.of(Graha.chandra).longitude);
  final first = lagna != null ? rashiOf(lagna) : moonD9;
  return Horoscope(
    input: h.input,
    birthUtc: h.birthUtc,
    julianDay: h.julianDay,
    ayanamsa: h.ayanamsa,
    lagnaLongitude: lagna,
    grahas: [
      for (final p in h.grahas)
        GrahaPosition(
          graha: p.graha,
          longitude: navamshaLongitude(p.longitude),
          speed: p.speed,
          bhava: (navamshaRashi(p.longitude) - first + 12) % 12 + 1,
        ),
    ],
    dasha: h.dasha,
  );
}

/// Vargottama: same rashi in the rashi chart and the navamsha.
bool vargottama(double lon) => rashiOf(lon) == navamshaRashi(lon);

class NavamshaMatch {
  const NavamshaMatch({required this.ok, required this.lines});

  /// True when nothing in the navamsha check is against the match.
  final bool ok;
  final List<String> lines;
}

/// Navamsha check for porondam (shown as extra information, not counted in
/// the 20): Chandra navamsha rashi count (2, 6, 8, 12 not good) and
/// friendship of the navamsha lagna lords.
NavamshaMatch navamshaMatch(Horoscope bride, Horoscope groom) {
  final b = navamshaRashi(bride.of(Graha.chandra).longitude);
  final g = navamshaRashi(groom.of(Graha.chandra).longitude);
  final count = (g - b + 12) % 12 + 1;
  final rashiOk = !{2, 6, 8, 12}.contains(count);
  final lines = <String>[
    'චන්ද්‍ර නවාංශ: මනාලිය ${rashiSi[b]}, මනාලයා ${rashiSi[g]} '
        '(ගණන $count, ${rashiOk ? 'ගැළපේ' : 'නොගැළපේ'}).',
  ];
  var ok = rashiOk;
  if (bride.lagnaLongitude != null && groom.lagnaLongitude != null) {
    final lb = rashiLord[navamshaRashi(bride.lagnaLongitude!)];
    final lg = rashiLord[navamshaRashi(groom.lagnaLongitude!)];
    final x = lb == lg ? 1 : (grahaFriendship[lb]?[lg] ?? 0);
    final y = lb == lg ? 1 : (grahaFriendship[lg]?[lb] ?? 0);
    final friends = x >= 0 && y >= 0;
    ok = ok && friends;
    lines.add('නවාංශ ලග්නාධිපතීන්: ${lb.si} සහ ${lg.si} '
        '(${x > 0 && y > 0 ? 'මිත්‍ර' : friends ? 'සම' : 'සතුරු'}).');
  }
  return NavamshaMatch(ok: ok, lines: lines);
}
