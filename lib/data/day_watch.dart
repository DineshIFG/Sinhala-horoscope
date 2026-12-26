/// Knows which day it is while the app stays open: when the app comes back
/// from the background on a new day (or midnight passes), the daily coins,
/// the streak, the notifications and the "අද" page are refreshed.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

class DayWatch extends ChangeNotifier {
  DayWatch._();
  static final DayWatch instance = DayWatch._();

  DateTime _day = dateOnly(DateTime.now());

  /// Today (local date, no time).
  DateTime get day => _day;

  AppLifecycleListener? _life;
  Timer? _midnight;
  Future<void> Function()? _onNewDay;

  static DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Starts watching. [onNewDay] runs before the listeners are told.
  void start(Future<void> Function() onNewDay) {
    _onNewDay = onNewDay;
    _life ??= AppLifecycleListener(onResume: check);
    _arm();
  }

  void _arm() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _midnight = Timer(next.difference(now), check);
  }

  /// Moves on to the new day if the date changed. Always tells listeners on
  /// a resume, because some cards depend on the time of day.
  Future<void> check() async {
    final d = dateOnly(DateTime.now());
    if (d != _day) {
      _day = d;
      try {
        await _onNewDay?.call();
      } catch (e) {
        debugPrint('new day: $e');
      }
    }
    _arm();
    notifyListeners();
  }
}
