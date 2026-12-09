import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/app_info.dart';

/// The display name lives in lib/app_info.dart; the native projects must
/// follow it so a rename is one edit (plus the iOS xcconfig line).
void main() {
  test('iOS display name matches appName', () {
    final x = File('ios/Flutter/AppName.xcconfig').readAsStringSync();
    expect(x, contains('APP_DISPLAY_NAME = $appName\n'));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, isNot(contains('<string>$appName</string>')));
    expect(plist, contains(r'$(APP_DISPLAY_NAME)'));
    for (final f in ['Debug', 'Release']) {
      expect(File('ios/Flutter/$f.xcconfig').readAsStringSync(), contains('#include "AppName.xcconfig"'));
    }
  });

  test('Android label comes from appName', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('lib/app_info.dart'));
    // The same pattern Gradle uses must find the name in app_info.dart.
    final src = File('lib/app_info.dart').readAsStringSync();
    expect(RegExp(r"appName\s*=\s*'([^']+)'").firstMatch(src)?.group(1), appName);
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains(r'android:label="${appName}"'));
  });

  test('no hard-coded app name left in Dart code', () {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.endsWith('app_info.dart')) continue;
      final lines = f.readAsLinesSync().where((l) => !l.trimLeft().startsWith('//'));
      expect(lines.where((l) => l.contains("'$appName") || l.contains("$appName'")), isEmpty, reason: f.path);
    }
  });

  test('file name slug is ASCII', () {
    expect(appFileSlug, matches(RegExp(r'^[a-z0-9]+$')));
  });
}
