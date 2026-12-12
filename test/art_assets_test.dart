import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/palm/palm_data.dart';
import 'package:hadahana/ui/art_banner.dart';

void main() {
  test('every palm answer picture is in assets/palm', () {
    for (final k in palmOptionPictures) {
      final i = k.indexOf('_');
      final path = palmOptionImage(k.substring(0, i), k.substring(i + 1))!;
      expect(File(path).existsSync(), isTrue, reason: path);
    }
    expect(palmOptionImage('life', 'nope'), isNull);
  });

  test('every banner picture is in assets/art and stays small', () {
    for (final p in AppArt.all) {
      final f = File(p);
      expect(f.existsSync(), isTrue, reason: p);
      expect(f.lengthSync(), lessThan(120 * 1024), reason: p);
    }
  });
}
