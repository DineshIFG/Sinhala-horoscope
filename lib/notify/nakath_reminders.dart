/// Good times the user asked to be reminded of. Saved on the phone and put
/// back into the notification plan every time it is made again.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/lang.dart';
import 'notify_open.dart';
import 'notify_plan.dart';

class NakathReminder {
  const NakathReminder({required this.title, required this.start, required this.end});

  /// "මඟුල්", "බබාට නම තැබීම" ...
  final String title;

  /// Sri Lanka wall-clock times.
  final DateTime start, end;

  String get key => '$title|${start.toIso8601String()}';

  Map<String, dynamic> toJson() => {'t': title, 's': start.toIso8601String(), 'e': end.toIso8601String()};

  factory NakathReminder.fromJson(Map<String, dynamic> j) =>
      NakathReminder(title: j['t'] as String, start: DateTime.parse(j['s'] as String), end: DateTime.parse(j['e'] as String));
}

class NakathReminders extends ChangeNotifier {
  NakathReminders._();
  static final NakathReminders instance = NakathReminders._();
  static const _key = 'nakath_reminders';

  /// Two notifications each; keeps the ids in their own range.
  static const maxItems = 20;

  List<NakathReminder> _items = [];

  /// Not yet past, soonest first.
  List<NakathReminder> get items => List.unmodifiable(_items);

  bool has(NakathReminder r) => _items.any((x) => x.key == r.key);

  Future<void> load({DateTime? now}) async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    _items = [];
    if (raw != null) {
      try {
        _items = [for (final m in jsonDecode(raw) as List) NakathReminder.fromJson((m as Map).cast<String, dynamic>())];
      } catch (_) {}
    }
    // A day's margin: the phone may be in another time zone.
    final t = (now ?? DateTime.now()).subtract(const Duration(days: 1));
    _items.removeWhere((r) => r.end.isBefore(t));
    notifyListeners();
  }

  /// Adds or removes [r]. False when the list is full.
  Future<bool> toggle(NakathReminder r) async {
    if (has(r)) {
      _items.removeWhere((x) => x.key == r.key);
    } else {
      if (_items.length >= maxItems) return false;
      _items = [..._items, r]..sort((a, b) => a.start.compareTo(b.start));
    }
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(_key, jsonEncode([for (final x in _items) x.toJson()]));
    return true;
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
String _hm(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// The evening before (18:00) and one hour before each saved time.
List<PlannedNotification> planNakathReminders(List<NakathReminder> items, DateTime now) {
  final out = <PlannedNotification>[];
  for (final (i, r) in items.indexed) {
    final span = '${_hm(r.start)} - ${_hm(r.end)}';
    final eve = DateTime(r.start.year, r.start.month, r.start.day - 1, 18);
    final hour = r.start.subtract(const Duration(hours: 1));
    if (eve.isAfter(now)) {
      out.add(PlannedNotification(
        id: 900 + i * 2,
        at: eve,
        title: tr('හෙට නැකත: ${r.title}', 'Tomorrow: ${r.title}', 'நாளை: ${r.title}'),
        body: tr('හොඳ වෙලාව $span. ඕනෑ දේවල් අදම ලෑස්ති කරගන්න.', 'Good time $span. Get things ready today.', 'நல்ல நேரம் $span. தேவையானதை இன்றே தயார் செய்யுங்கள்.'),
        payload: NotifyTarget.nakath,
      ));
    }
    if (hour.isAfter(now)) {
      out.add(PlannedNotification(
        id: 901 + i * 2,
        at: hour,
        title: tr('තව පැයකින්: ${r.title}', 'In one hour: ${r.title}', 'இன்னும் ஒரு மணி நேரத்தில்: ${r.title}'),
        body: tr('හොඳ වෙලාව $span.', 'Good time $span.', 'நல்ல நேரம் $span.'),
        payload: NotifyTarget.nakath,
      ));
    }
  }
  return out;
}
