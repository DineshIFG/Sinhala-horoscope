/// Local notifications (no server): schedules the next week of morning
/// palapala and the poya / graha maaru reminders. Re-planned every time the
/// app opens and when the settings change.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import 'notify_plan.dart';

class NotifyService extends ChangeNotifier {
  NotifyService._();
  static final NotifyService instance = NotifyService._();

  static const _kDaily = 'notify_daily';
  static const _kEvents = 'notify_events';
  static const _kHour = 'notify_hour';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool daily = true;
  bool events = true;
  int hour = 7;

  bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    daily = p.getBool(_kDaily) ?? true;
    events = p.getBool(_kEvents) ?? true;
    hour = p.getInt(_kHour) ?? 7;
    if (!supported) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _ready = true;
  }

  Future<void> _askPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  Future<void> update({bool? daily, bool? events, int? hour}) async {
    final p = await SharedPreferences.getInstance();
    if (daily != null) await p.setBool(_kDaily, this.daily = daily);
    if (events != null) await p.setBool(_kEvents, this.events = events);
    if (hour != null) await p.setInt(_kHour, this.hour = hour);
    notifyListeners();
  }

  /// Cancels everything and schedules again for [main] (the first saved
  /// horoscope, or null).
  Future<void> reschedule(Horoscope? main, {LithaPlace place = const LithaPlace()}) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    if (!daily && !events) return;
    await _askPermission();
    initTimeZones();
    final loc = tz.getLocation(place.timeZone);
    final nowTz = tz.TZDateTime.now(loc);
    final eph = SwephEphemeris();
    final plan = planNotifications(
      now: DateTime(nowTz.year, nowTz.month, nowTz.day, nowTz.hour, nowTz.minute),
      pos: (t) => currentPositions(eph, t),
      h: main,
      place: place,
      dailyHour: hour,
      daily: daily,
      events: events,
    );
    for (final n in plan) {
      final details = NotificationDetails(
        android: AndroidNotificationDetails('palapala', 'පලාපල',
            channelDescription: 'උදේ පලාපල, පොහොය හා ග්‍රහ මාරු',
            importance: Importance.defaultImportance,
            styleInformation: BigTextStyleInformation(n.body)),
        iOS: const DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: tz.TZDateTime(loc, n.at.year, n.at.month, n.at.day, n.at.hour, n.at.minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.title,
        body: n.body,
      );
    }
  }
}
