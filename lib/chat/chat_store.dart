/// Keeps each person's last questions and answers, on the phone only.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../palapala/palapala.dart';

class ChatMessage {
  const ChatMessage(this.text, {this.fromUser = false, this.more});
  final String text;
  final bool fromUser;

  /// Palapala group behind "see more".
  final PalapalaGroup? more;

  Map<String, dynamic> toJson() => {'t': text, if (fromUser) 'u': true, if (more != null) 'm': more!.name};

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        j['t'] as String,
        fromUser: j['u'] as bool? ?? false,
        more: PalapalaGroup.values.where((g) => g.name == j['m']).firstOrNull,
      );
}

abstract final class ChatStore {
  static const maxMessages = 40;

  static String keyFor(String profileId) => 'chat_$profileId';

  static Future<List<ChatMessage>> load(String profileId) async {
    final raw = (await SharedPreferences.getInstance()).getString(keyFor(profileId));
    if (raw == null) return const [];
    try {
      return [for (final m in jsonDecode(raw) as List) ChatMessage.fromJson((m as Map).cast<String, dynamic>())];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> save(String profileId, List<ChatMessage> all) async {
    final last = all.length <= maxMessages ? all : all.sublist(all.length - maxMessages);
    await (await SharedPreferences.getInstance()).setString(keyFor(profileId), jsonEncode([for (final m in last) m.toJson()]));
  }

  static Future<void> clear(String profileId) async =>
      (await SharedPreferences.getInstance()).remove(keyFor(profileId));
}
