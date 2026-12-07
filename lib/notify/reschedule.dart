import 'package:flutter/foundation.dart';

import '../data/profile_store.dart';
import '../ui/home_screen.dart';
import 'notify_service.dart';

/// Re-plans notifications for the first saved horoscope.
Future<void> rescheduleNotifications(ProfileStore store) async {
  try {
    final main = store.items.isEmpty ? null : horoscopeOf(store.items.first);
    await NotifyService.instance.reschedule(main);
  } catch (e) {
    debugPrint('notifications: $e');
  }
}
