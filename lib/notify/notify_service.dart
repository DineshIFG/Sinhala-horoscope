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
import 'nakath_reminders.dart';
import 'notify_open.dart';
import 'notify_plan.dart';

class NotifyService extends ChangeNotifier {
  NotifyService._();
  static final NotifyService instance = NotifyService._();

  static const _kDaily = 'notify_daily';
  static const _kEvents = 'notify_events';
  static const _kHour = 'notify_hour';
  static const _kRahu = 'notify_rahu';
  static const _kBirthdays = 'notify_birthdays';
  static const _kEvening = 'notify_evening';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool daily = true;
  bool events = true;
  int hour = 7;

  /// A reminder 15 minutes before Rahu kalaya (off at first).
  bool rahu = false;
  bool birthdays = true;

  /// "How is tomorrow?" at 19:30. Off until the user says yes; null while
  /// they have not been asked.
  bool? evening;

  bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    daily = p.getBool(_kDaily) ?? true;
    events = p.getBool(_kEvents) ?? true;
    hour = p.getInt(_kHour) ?? 7;
    rahu = p.getBool(_kRahu) ?? false;
    birthdays = p.getBool(_kBirthdays) ?? true;
    evening = p.getBool(_kEvening);
    if (!supported) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // iPhone: do not ask at the first start; ask when notifications are
        // first scheduled (_askPermission), like on Android 13+.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => NotifyOpen.instance.open(r.payload),
    );
    _ready = true;
    // The app was closed and a tap on a notification started it.
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) NotifyOpen.instance.open(launch?.notificationResponse?.payload);
    } catch (e) {
      debugPrint('notification launch: $e');
    }
  }

  /// Asks the phone for permission to show notifications (Android 13+ and
  /// iPhone). Used by the "how to start" guide.
  Future<void> askPermission() async {
    if (_ready) await _askPermission();
  }

  Future<void> _askPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  Future<void> update({bool? daily, bool? events, int? hour, bool? rahu, bool? birthdays, bool? evening}) async {
    final p = await SharedPreferences.getInstance();
    if (daily != null) await p.setBool(_kDaily, this.daily = daily);
    if (events != null) await p.setBool(_kEvents, this.events = events);
    if (hour != null) await p.setInt(_kHour, this.hour = hour);
    if (rahu != null) await p.setBool(_kRahu, this.rahu = rahu);
    if (evening != null) await p.setBool(_kEvening, this.evening = evening);
    if (birthdays != null) await p.setBool(_kBirthdays, this.birthdays = birthdays);
    notifyListeners();
  }

  /// Cancels everything and schedules again for [main] (the first saved
  /// horoscope, or null).
  Future<void> reschedule(List<NotifyPerson> people, {LithaPlace place = const LithaPlace()}) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    final nakath = NakathReminders.instance.items;
    if (nakath.isEmpty && !daily && !events && !rahu && !birthdays && evening != true) return;
    await _askPermission();
    initTimeZones();
    final loc = tz.getLocation(place.timeZone);
    final nowTz = tz.TZDateTime.now(loc);
    final eph = SwephEphemeris();
    var plan = planNotifications(
      now: DateTime(nowTz.year, nowTz.month, nowTz.day, nowTz.hour, nowTz.minute),
      pos: (t) => currentPositions(eph, t),
      people: people,
      place: place,
      dailyHour: hour,
      daily: daily,
      events: events,
      rahuAlert: rahu,
      birthdays: birthdays,
      evening: evening ?? false,
      comeBack: daily,
    );
    plan.addAll(planNakathReminders(nakath, DateTime(nowTz.year, nowTz.month, nowTz.day, nowTz.hour, nowTz.minute)));
    // iOS keeps only 64 pending notifications; keep the soonest ones (the
    // plan is made again every time the app opens).
    if (defaultTargetPlatform == TargetPlatform.iOS) plan = soonestFirst(plan, iosPendingLimit);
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
        payload: n.payload,
      );
    }
  }
}
