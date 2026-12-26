/// Saves profiles on the phone (SharedPreferences, as JSON). Nothing leaves
/// the device. Export / import use the same JSON for backup.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../chat/chat_store.dart';
import 'profile.dart';

const int backupSchemaVersion = 1;
const String _key = 'profiles_v1';

class ProfileStore extends ChangeNotifier {
  final List<Profile> _items = [];
  bool _loaded = false;

  List<Profile> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _items.clear();
    if (raw != null) {
      try {
        _items.addAll(decodeProfiles(raw));
      } catch (_) {}
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, encodeProfiles(_items));
    notifyListeners();
  }

  Future<void> save(Profile p) async {
    final i = _items.indexWhere((x) => x.id == p.id);
    if (i >= 0) {
      _items[i] = p;
    } else {
      _items.insert(0, p);
    }
    await _persist();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((x) => x.id == id);
    await ChatStore.clear(id);
    await _persist();
  }

  String exportJson() => encodeProfiles(_items);

  /// Adds profiles from a backup. Returns how many were new.
  Future<int> importJson(String raw) async {
    final incoming = decodeProfiles(raw);
    var added = 0;
    for (final p in incoming) {
      if (_items.any((x) => x.id == p.id)) continue;
      _items.add(p);
      added++;
    }
    await _persist();
    return added;
  }
}

String encodeProfiles(List<Profile> list) => const JsonEncoder.withIndent(' ').convert({
      'app': 'hadahana',
      'version': backupSchemaVersion,
      'profiles': [for (final p in list) p.toJson()],
    });

List<Profile> decodeProfiles(String raw) {
  final j = jsonDecode(raw);
  final list = (j is Map ? j['profiles'] : j) as List;
  return [for (final m in list) Profile.fromJson((m as Map).cast<String, dynamic>())];
}

String newProfileId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36);
