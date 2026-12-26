/// "දින පොත": how each day went, marked by the user in the evening, next to
/// the stars the app gave that day. Saved on the phone only.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/lang.dart';

enum DayMood {
  hard('අමාරුයි', 'Hard', 'கடினம்', '😟'),
  okay('සාමාන්‍යයි', 'So-so', 'சுமார்', '🙂'),
  good('හොඳයි', 'Good', 'நல்லது', '😄');

  const DayMood(this.si, this.en, this.ta, this.face);
  final String si, en, ta, face;
  String get loc => tr(si, en, ta);
}

class DiaryEntry {
  const DiaryEntry(this.mood, this.stars);
  final DayMood mood;

  /// The day's stars (1..5) when it was marked.
  final int stars;

  /// The palapala said the same: 1-2 hard, 3 so-so, 4-5 good.
  bool get matched => mood == (stars <= 2 ? DayMood.hard : (stars == 3 ? DayMood.okay : DayMood.good));
}

class Diary extends ChangeNotifier {
  Diary._();
  static final Diary instance = Diary._();
  static const _key = 'diary_v1';

  final Map<String, DiaryEntry> _days = {};
  bool _loaded = false;
  bool get loaded => _loaded;
  bool get isEmpty => _days.isEmpty;

  static String keyOf(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DiaryEntry? operator [](DateTime d) => _days[keyOf(d)];

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    _days.clear();
    if (raw != null) {
      try {
        for (final e in (jsonDecode(raw) as Map).entries) {
          final v = (e.value as List).cast<int>();
          _days[e.key as String] = DiaryEntry(DayMood.values[v[0]], v[1]);
        }
      } catch (e) {
        debugPrint('diary: $e');
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> mark(DateTime day, DayMood mood, int stars) async {
    _days[keyOf(day)] = DiaryEntry(mood, stars);
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(
        _key, jsonEncode({for (final e in _days.entries) e.key: [e.value.mood.index, e.value.stars]}));
  }

  /// Days marked in a month, and how many matched the palapala.
  (int marked, int matched) month(int year, int month) {
    final prefix = keyOf(DateTime(year, month)).substring(0, 8);
    final list = [for (final e in _days.entries) if (e.key.startsWith(prefix)) e.value];
    return (list.length, list.where((e) => e.matched).length);
  }
}
