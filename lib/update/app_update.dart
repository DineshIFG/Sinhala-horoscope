/// Google Play in-app updates (Android only).
///
/// On start we ask Play if a newer version is out. By default the update
/// downloads quietly in the background (the "flexible" flow); when it is
/// ready, a small bar asks the user to restart the app to finish it.
///
/// For a critical release, set [AppUpdate.immediate] to `true` before
/// building: Play then shows its own full-screen update page right away.
///
/// This only works for builds installed from the Play Store. Debug builds,
/// tests, iOS and side-loaded APKs skip it, and every failure is silent.
/// To try it out, use Play "internal app sharing" (see the PR notes).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import '../i18n/lang.dart';

/// Messenger of the whole app, so the "restart" bar can show on any screen.
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// What to do with the answer from Play.
enum UpdateAction { none, flexible, immediate, askRestart }

class AppUpdate {
  AppUpdate._();
  static final AppUpdate instance = AppUpdate._();

  /// Turn on for a critical release: the user must update before using the
  /// app (Play's full-screen page). Off = quiet background download.
  static const bool immediate = false;

  /// Only release builds on Android talk to Play. Tests can change this.
  static bool enabled = shouldCheck(
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
    isRelease: kReleaseMode,
  );

  /// The guard: Android, release build, not the web.
  static bool shouldCheck({
    required bool isWeb,
    required TargetPlatform platform,
    required bool isRelease,
  }) =>
      !isWeb && isRelease && platform == TargetPlatform.android;

  /// Picks the flow from Play's answer.
  static UpdateAction decide({
    required UpdateAvailability availability,
    required InstallStatus installStatus,
    required bool flexibleAllowed,
    required bool immediateAllowed,
    bool wantImmediate = immediate,
  }) {
    // Downloaded last time but not installed yet: just ask to restart.
    if (installStatus == InstallStatus.downloaded) return UpdateAction.askRestart;
    if (availability == UpdateAvailability.developerTriggeredUpdateInProgress) {
      // An immediate update that was cut off: Play wants it finished.
      return immediateAllowed ? UpdateAction.immediate : UpdateAction.none;
    }
    if (availability != UpdateAvailability.updateAvailable) return UpdateAction.none;
    if (wantImmediate && immediateAllowed) return UpdateAction.immediate;
    if (flexibleAllowed) return UpdateAction.flexible;
    return UpdateAction.none;
  }

  bool _running = false;

  /// Checks Play once. Safe to call at any time; never throws.
  Future<void> check() async {
    if (!enabled || _running) return;
    _running = true;
    try {
      final info = await InAppUpdate.checkForUpdate();
      final action = decide(
        availability: info.updateAvailability,
        installStatus: info.installStatus,
        flexibleAllowed: info.flexibleUpdateAllowed,
        immediateAllowed: info.immediateUpdateAllowed,
      );
      switch (action) {
        case UpdateAction.none:
          break;
        case UpdateAction.immediate:
          await InAppUpdate.performImmediateUpdate();
        case UpdateAction.flexible:
          // Completes once the download is done (or the user says no).
          final r = await InAppUpdate.startFlexibleUpdate();
          if (r == AppUpdateResult.success) _askRestart();
        case UpdateAction.askRestart:
          _askRestart();
      }
    } catch (_) {
      // Not from Play Store, no Play services, offline ...: stay quiet.
    } finally {
      _running = false;
    }
  }

  void _askRestart() {
    final messenger = appMessengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(SnackBar(
      key: const Key('update-ready'),
      duration: const Duration(days: 1), // stays until tapped or swiped
      content: Text(updateReadyText()),
      action: SnackBarAction(
        label: updateRestartLabel(),
        onPressed: () => InAppUpdate.completeFlexibleUpdate().catchError((_) {}),
      ),
    ));
  }
}

/// Bar text when the new version has downloaded.
String updateReadyText() => tr(
      'ඇප් එකේ අලුත් update එක ලෑස්තියි. දාන්න ඇප් එක පොඩ්ඩකට වැහිලා ආයෙ ඇරෙනවා.',
      'A new version of the app is ready. The app will close and open again to finish.',
      'செயலியின் புதிய பதிப்பு தயார். முடிக்க செயலி மூடி மீண்டும் திறக்கும்.',
    );

/// Button on that bar.
String updateRestartLabel() => tr('දැන් දාන්න', 'Update now', 'இப்போது புதுப்பி');
