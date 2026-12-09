import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/data/places.dart';

/// Birth places: every Sri Lankan town must sit inside the island, use the
/// Colombo time zone, have a Sinhala name and appear only once.
void main() {
  final data = jsonDecode(File('assets/data/places.json').readAsStringSync());
  final places = (data['places'] as List).cast<Map<String, dynamic>>();
  final lk = places.where((p) => p['c'] == 'LK').toList();

  test('Sri Lankan towns are inside Sri Lanka, Asia/Colombo, with Sinhala names', () {
    expect(lk.length, greaterThanOrEqualTo(230));
    for (final p in lk) {
      final la = (p['la'] as num).toDouble();
      final lo = (p['lo'] as num).toDouble();
      expect(la, inInclusiveRange(5.85, 9.9), reason: p['n'] as String);
      expect(lo, inInclusiveRange(79.5, 81.95), reason: p['n'] as String);
      expect(p['tz'], 'Asia/Colombo', reason: p['n'] as String);
      expect((p['s'] as String).isNotEmpty, isTrue, reason: p['n'] as String);
    }
  });

  test('no duplicate Sri Lankan town names', () {
    String norm(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    final seen = <String>{};
    for (final p in lk) {
      expect(seen.add(norm(p['n'] as String)), isTrue, reason: 'duplicate ${p['n']}');
    }
  });

  test('Sri Lankan towns come before places abroad', () {
    final firstAbroad = places.indexWhere((p) => p['c'] != 'LK');
    expect(places.skip(firstAbroad).any((p) => p['c'] == 'LK'), isFalse);
  });

  test('new towns can be found in English and Sinhala', () {
    final all = [
      for (final m in lk)
        Place(m['n'] as String, m['s'] as String, (m['la'] as num).toDouble(),
            (m['lo'] as num).toDouble(), m['tz'] as String, m['c'] as String),
    ];
    expect(all.where((p) => p.matches('nugegoda')).length, 1);
    expect(all.where((p) => p.matches('නුගේගොඩ')).length, 1);
    expect(all.where((p) => p.matches('tissamaharama')).length, 1);
    expect(all.where((p) => p.matches('කල්පිටිය')).length, 1);
  });

  test('built-in fallback list stays inside Sri Lanka', () {
    for (final p in sriLankaPlaces) {
      expect(p.lat, inInclusiveRange(5.85, 9.9), reason: p.name);
      expect(p.lon, inInclusiveRange(79.5, 81.95), reason: p.name);
    }
  });
}
