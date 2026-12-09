/// The app's display name, in ONE place.
///
/// To rename the app (e.g. to "Nakath", "Lagna Mithuru" or "Dawasa"):
///   1. change [appName] below;
///   2. change APP_DISPLAY_NAME in ios/Flutter/AppName.xcconfig (iPhone home
///      screen; test/app_name_test.dart fails until the two match).
/// Android reads this file at build time (android/app/build.gradle.kts), so
/// the launcher label and the widget name follow it automatically.
/// The package / bundle id (lk.lagnachat.app) stays the same: changing it
/// would make a new app on the Play Store.
/// Not covered: web/index.html and web/manifest.json (web build only).
library;

const String appName = 'LagnaChat';

/// Lower-case, ASCII form used in file names (PDF, share images).
final String appFileSlug = appName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
