import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/profile.dart';
import '../data/profile_store.dart';
import '../data/relation.dart';
import '../ui/home_screen.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../widget/home_widget_sync.dart';
import 'notify_plan.dart';
import 'notify_service.dart';

/// Family members to notify: charts with notify on, "me" first, at most
/// [maxNotifyProfiles].
List<Profile> notifyProfiles(List<Profile> all) {
  final list = all.where((p) => p.notify).toList();
  list.sort((a, b) => (a.relation == Relation.self ? 0 : 1).compareTo(b.relation == Relation.self ? 0 : 1));
  return list.take(maxNotifyProfiles).toList();
}

/// Re-plans the notifications for the family's saved charts.
Future<void> rescheduleNotifications(ProfileStore store) async {
  try {
    final people = [
      for (final p in notifyProfiles(store.items)) NotifyPerson(horoscopeOf(p), label: p.relation?.loc, id: p.id),
    ];
    await NotifyService.instance.reschedule(people);
  } catch (e) {
    debugPrint('notifications: $e');
  }
  try {
    final main = notifyProfiles(store.items).firstOrNull ?? store.items.firstOrNull;
    final eph = SwephEphemeris();
    await syncHomeWidget(widgetDays(now: DateTime.now(), pos: (t) => currentPositions(eph, t), h: main == null ? null : horoscopeOf(main)));
  } catch (e) {
    debugPrint('home widget: $e');
  }
}

Timer? _debounce;

/// Re-plans a little after the saved charts change (add, edit, delete).
void watchProfilesForNotifications(ProfileStore store) {
  store.addListener(() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => rescheduleNotifications(store));
  });
}
