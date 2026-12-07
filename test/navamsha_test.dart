import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/navamsha.dart';

import 'helpers.dart';

void main() {
  test('navamsha rashi: Mesha starts from Mesha, Vrushabha from Makara, Mithuna from Thula', () {
    expect(navamshaRashi(1), 0); // Mesha 1°: Mesha navamsha
    expect(navamshaRashi(29), 8); // Mesha 29°: Dhanu
    expect(navamshaRashi(31), 9); // Vrushabha 1°: Makara
    expect(navamshaRashi(61), 6); // Mithuna 1°: Thula
    expect(navamshaRashi(91), 3); // Kataka 1°: Kataka (vargottama)
    expect(vargottama(91), isTrue);
  });

  test('navamsha chart keeps grahas and moves them to the D9 rashi', () {
    final h = chart(3);
    final d9 = navamshaOf(h);
    expect(d9.grahas.length, h.grahas.length);
    for (final g in Graha.values) {
      expect(d9.of(g).rashi, navamshaRashi(h.of(g).longitude));
    }
    expect(d9.lagnaRashi, navamshaRashi(h.lagnaLongitude!));
    expect(d9.of(Graha.ravi).bhava, (d9.of(Graha.ravi).rashi - d9.lagnaRashi! + 12) % 12 + 1);
  });

  test('navamsha match gives lines', () {
    final m = navamshaMatch(chart(3), chart(5, shift: 7));
    expect(m.lines.length, 2);
  });
}
