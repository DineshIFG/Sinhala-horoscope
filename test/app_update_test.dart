import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/update/app_update.dart';
import 'package:in_app_update/in_app_update.dart';

void main() {
  group('guard', () {
    test('only Android release builds check Play', () {
      expect(AppUpdate.shouldCheck(isWeb: false, platform: TargetPlatform.android, isRelease: true), isTrue);
      expect(AppUpdate.shouldCheck(isWeb: false, platform: TargetPlatform.android, isRelease: false), isFalse);
      expect(AppUpdate.shouldCheck(isWeb: false, platform: TargetPlatform.iOS, isRelease: true), isFalse);
      expect(AppUpdate.shouldCheck(isWeb: true, platform: TargetPlatform.android, isRelease: true), isFalse);
    });

    test('off in tests, and check() is a silent no-op', () async {
      expect(AppUpdate.enabled, isFalse);
      await AppUpdate.instance.check(); // must not throw or touch the plugin
    });

    test('flexible is the default', () {
      expect(AppUpdate.immediate, isFalse);
    });
  });

  group('decide', () {
    UpdateAction d(UpdateAvailability a,
            {InstallStatus s = InstallStatus.unknown,
            bool flex = true,
            bool imm = true,
            bool wantImmediate = false}) =>
        AppUpdate.decide(
          availability: a,
          installStatus: s,
          flexibleAllowed: flex,
          immediateAllowed: imm,
          wantImmediate: wantImmediate,
        );

    test('no update -> nothing', () {
      expect(d(UpdateAvailability.updateNotAvailable), UpdateAction.none);
      expect(d(UpdateAvailability.unknown), UpdateAction.none);
    });

    test('update -> flexible by default, immediate when asked', () {
      expect(d(UpdateAvailability.updateAvailable), UpdateAction.flexible);
      expect(d(UpdateAvailability.updateAvailable, wantImmediate: true), UpdateAction.immediate);
      expect(d(UpdateAvailability.updateAvailable, wantImmediate: true, imm: false), UpdateAction.flexible);
      expect(d(UpdateAvailability.updateAvailable, flex: false), UpdateAction.none);
    });

    test('already downloaded -> ask to restart', () {
      expect(d(UpdateAvailability.updateAvailable, s: InstallStatus.downloaded), UpdateAction.askRestart);
      expect(d(UpdateAvailability.updateNotAvailable, s: InstallStatus.downloaded), UpdateAction.askRestart);
    });

    test('interrupted immediate update is resumed', () {
      expect(d(UpdateAvailability.developerTriggeredUpdateInProgress), UpdateAction.immediate);
      expect(d(UpdateAvailability.developerTriggeredUpdateInProgress, imm: false), UpdateAction.none);
    });
  });
}
