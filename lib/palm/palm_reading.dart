/// A person's palm answers (saved on the phone) and the "hand + lagna"
/// cards that compare them with the horoscope.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../i18n/lang.dart';
import 'palm_data.dart';

enum PalmHand { right, left }

class PalmAnswers {
  const PalmAnswers({this.hand = PalmHand.right, this.answers = const {}});

  final PalmHand hand;

  /// Question id -> option id (or [palmUnsure]).
  final Map<String, String> answers;

  bool get complete => palmQuestions.every((q) => answers.containsKey(q.id));

  /// Answered questions with a real option (not "can't tell"), in question order.
  List<(PalmQuestion, PalmOption)> get chosen => [
        for (final q in palmQuestions)
          if (q.option(answers[q.id]) case final o?) (q, o),
      ];

  PalmAnswers withAnswer(String q, String option) => PalmAnswers(hand: hand, answers: {...answers, q: option});
  PalmAnswers withHand(PalmHand h) => PalmAnswers(hand: h, answers: answers);

  Map<String, dynamic> toJson() => {'hand': hand.name, 'a': answers};

  factory PalmAnswers.fromJson(Map<String, dynamic> j) => PalmAnswers(
        hand: PalmHand.values.firstWhere((h) => h.name == j['hand'], orElse: () => PalmHand.right),
        answers: {for (final e in ((j['a'] as Map?) ?? {}).entries) e.key as String: e.value as String},
      );
}

/// Saves answers per profile, on the phone only.
class PalmStore {
  static String _key(String profileId) => 'palm_$profileId';

  static Future<PalmAnswers?> load(String profileId) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key(profileId));
    if (raw == null) return null;
    try {
      return PalmAnswers.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(String profileId, PalmAnswers a) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key(profileId), jsonEncode(a.toJson()));
  }

  static Future<void> clear(String profileId) async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key(profileId));
  }
}

/// Coin unlock key for one person's full palm report.
String palmUnlockKey(String profileId) => 'palm|$profileId';

enum PalmLink { agrees, grows, neutral }

/// One "hand + lagna" card.
class PalmLagnaCard {
  const PalmLagnaCard(this.question, this.option, this.graha, this.link);
  final PalmQuestion question;
  final PalmOption option;
  final Graha graha;
  final PalmLink link;

  String get title => '${question.part} + ${graha.loc}';

  /// Sinhala, plain words, no fear and no astrology jargon.
  String get text => switch (link) {
        PalmLink.agrees =>
          'ඔයාගේ අතේ පේන මේ ගතිය (${_trait(option)}) ඔයාගේ හඳහනේ ${graha.si} ග්‍රහයාත් හොඳ තැනක ඉඳන් පෙන්නනවා. ඒ නිසා මේක ඔයාගේ ලොකු ශක්තියක්.',
        PalmLink.grows =>
          'අතේ පේන මේ ගතිය (${_trait(option)}) ඔයාගේ හඳහනේ ${graha.si} ග්‍රහයා එච්චර එළියට පෙන්නන්නේ නැහැ. ටිකක් පුරුදු කළොත් මේ හැකියාව ඉක්මනින් වැඩෙනවා.',
        PalmLink.neutral =>
          'අතේ පේන මේ ගතිය (${_trait(option)}) ගැන ඔයාගේ හඳහනේ ${graha.si} ග්‍රහයා සාමාන්‍ය තැනක ඉන්නවා. ඔයා දෙන අවධානය අනුව මේ ගතිය වැඩෙනවා.',
      };
}

/// "පොළොව අත: වැඩ කරන ... කෙනෙක්." -> "වැඩ කරන ... කෙනෙක්"
String _trait(PalmOption o) {
  var s = o.short;
  final colon = s.indexOf(':');
  if (colon >= 0) s = s.substring(colon + 1);
  s = s.trim();
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s;
}

const _goodHouses = {1, 4, 5, 7, 9, 10, 11};
const _hardHouses = {6, 8, 12};

PalmLink palmLinkFor(Horoscope h, Graha g) {
  final p = h.of(g);
  final housesKnown = h.lagnaRashi != null;
  if (p.uchcha || p.swakshethra || (housesKnown && _goodHouses.contains(p.bhava))) return PalmLink.agrees;
  if (p.neecha || (housesKnown && _hardHouses.contains(p.bhava))) return PalmLink.grows;
  return PalmLink.neutral;
}

/// Up to [max] cards, one per graha, in question order.
List<PalmLagnaCard> palmLagnaCards(PalmAnswers a, Horoscope h, {int max = 4}) {
  final seen = <Graha>{};
  final out = <PalmLagnaCard>[];
  for (final (q, o) in a.chosen) {
    final g = o.graha;
    if (g == null || !seen.add(g)) continue;
    out.add(PalmLagnaCard(q, o, g, palmLinkFor(h, g)));
    if (out.length == max) break;
  }
  return out;
}
