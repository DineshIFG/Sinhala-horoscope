/// Where a tapped notification leads. The notification carries a short
/// payload; the home screen listens here and opens the right page.
library;

import 'package:flutter/foundation.dart';

abstract final class NotifyTarget {
  static const today = 'today';
  static const tomorrow = 'tomorrow';
  static const avurudu = 'avurudu';
  static const nakath = 'nakath';

  /// Today for one saved person.
  static String todayOf(String? id) => id == null ? today : 'today:$id';

  /// The year ahead of one saved person (birthdays).
  static String yearOf(String? id) => id == null ? today : 'year:$id';
}

class NotifyOpen extends ChangeNotifier {
  NotifyOpen._();
  static final NotifyOpen instance = NotifyOpen._();

  String? _pending;

  void open(String? payload) {
    if (payload == null || payload.isEmpty) return;
    _pending = payload;
    notifyListeners();
  }

  /// The payload not yet handled, once.
  String? take() {
    final p = _pending;
    _pending = null;
    return p;
  }
}
