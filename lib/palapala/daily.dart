/// Daily palapala ("අද දවසේ පලාපල") for the 12 lagna, and a personal
/// version for one horoscope. Based on where Chandra is today, counted from
/// the lagna (as Sri Lankan newspaper palapala do), plus the tara bala of
/// today's nakath for a personal chart. Pure Dart.
///
/// TODO(have the texts reviewed by an astrologer / a good Sinhala writer).
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';

class DailyReading {
  const DailyReading({
    required this.lagna,
    required this.house,
    required this.stars,
    required this.text,
    required this.colour,
    required this.number,
    this.taraText,
  });

  /// Rashi of the lagna (0 Mesha .. 11 Meena).
  final int lagna;

  /// House of today's Chandra counted from the lagna, 1..12.
  final int house;

  /// 1..5.
  final int stars;
  final String text;
  final String colour;
  final int number;

  /// Personal only: tara bala line.
  final String? taraText;
}

/// Chandra in each house from the lagna: (stars, text).
const List<(int, String)> moonHouseText = [
  (3, 'සිතට සැහැල්ලුවක් දැනෙන දවසකි. ඔබේම කටයුතු හා සෞඛ්‍යය ගැන අවධානය යොමු කරන්න. '
      'හදිසි තීරණ නොගෙන, සන්සුන්ව වැඩ කළොත් දවස හොඳින් ගෙවේ.'),
  (2, 'මුදල් වියදම් වැඩි විය හැකි දවසකි. කතා කරන විට වචන ගැන සැලකිලිමත් වන්න. '
      'පවුලේ අයගේ අදහස්වලට ඇහුම්කන් දීම ගැටලු අඩු කරයි.'),
  (5, 'උත්සාහයට හොඳ ප්‍රතිඵල ලැබෙන දවසකි. ගමන් බිමන්, දුරකථන හා ලිපි කටයුතු සාර්ථකයි. '
      'සහෝදරයන්ගෙන් හා මිතුරන්ගෙන් සහය ලැබේ.'),
  (2, 'සිතේ නොසන්සුන්තාවක් ඇති විය හැකිය. නිවසේ හා වාහන කටයුතුවලදී ප්‍රවේශම් වන්න. '
      'මවගේ සෞඛ්‍යය ගැන සොයා බලන්න.'),
  (3, 'අධ්‍යාපන හා නිර්මාණ කටයුතුවලට කාලය යොදන්න. දරුවන් ගැන සැලකිලිමත් වන්න. '
      'ලොකු ආයෝජන අද කල් දැමීම හොඳයි.'),
  (5, 'බාධා ජය ගන්නා දවසකි. තරඟ, නඩු හා රැකියාවේ ගැටලු ඔබට වාසි ලෙස විසඳේ. '
      'සෞඛ්‍යය ගැන සාමාන්‍ය සැලකිල්ලක් ප්‍රමාණවත්.'),
  (4, 'සහකරු / සහකාරිය හා හවුල්කරුවන් සමඟ සතුටින් ගත කළ හැකි දවසකි. '
      'නව හමුවීම් හා ගනුදෙනු සාර්ථක විය හැකිය.'),
  (1, 'මඳක් අපහසු දවසකි. ගමන් බිමන් හා අවදානම් සහිත කටයුතුවලදී ප්‍රවේශම් වන්න. '
      'ණය දීම හා ගැනීම අද නොකරන්න; ඉවසීමෙන් සිටින්න.'),
  (3, 'වැඩිහිටියන්ගේ හා ගුරුවරුන්ගේ උපදෙස් ප්‍රයෝජනවත් වේ. ආගමික කටයුතුවලට හොඳයි. '
      'කටයුතු මඳක් ප්‍රමාද විය හැකි නිසා ඉවසන්න.'),
  (5, 'රැකියාවේ හා ව්‍යාපාරයේ ඉදිරියට යන දවසකි. ඔබේ වැඩට පිළිගැනීමක් ලැබේ. '
      'වැදගත් කටයුතු අද ආරම්භ කළ හැකිය.'),
  (5, 'ලාභ හා සතුට ගෙන එන දවසකි. බලාපොරොත්තු ඉටු වේ; මිතුරන්ගෙන් ශුභ ආරංචි ලැබේ.'),
  (2, 'වියදම් හා වෙහෙස වැඩි විය හැකිය. හොඳින් විවේක ගන්න. '
      'රහස් හා වැදගත් ලේඛන ගැන සැලකිලිමත් වන්න.'),
];

/// Lucky colour by the lord of the lagna.
const Map<Graha, String> _colour = {
  Graha.ravi: 'තැඹිලි',
  Graha.chandra: 'සුදු',
  Graha.kuja: 'රතු',
  Graha.budha: 'කොළ',
  Graha.guru: 'කහ',
  Graha.shukra: 'ලා නිල්',
  Graha.shani: 'තද නිල්',
};

/// Lucky number by the lord of the lagna.
const Map<Graha, int> _number = {
  Graha.ravi: 1,
  Graha.chandra: 2,
  Graha.guru: 3,
  Graha.budha: 5,
  Graha.shukra: 6,
  Graha.shani: 8,
  Graha.kuja: 9,
};

/// Tara bala names and whether each is good (count 1..9).
const List<(String, bool?)> _tara = [
  ('ජන්ම තාරා', null),
  ('සම්පත් තාරා', true),
  ('විපත් තාරා', false),
  ('ක්ෂේම තාරා', true),
  ('ප්‍රත්‍යක් තාරා', false),
  ('සාධක තාරා', true),
  ('නෛධන තාරා', false),
  ('මිත්‍ර තාරා', true),
  ('පරම මිත්‍ර තාරා', true),
];

/// Tara count (1..9) from the janma nakath to today's nakath.
int taraOf(int janmaNakath, int todayNakath) => (todayNakath - janmaNakath + 27) % 27 % 9 + 1;

DailyReading dailyForLagna(int lagna, int moonRashi) {
  final house = (moonRashi - lagna + 12) % 12 + 1;
  final (stars, text) = moonHouseText[house - 1];
  final lord = rashiLord[lagna];
  return DailyReading(
    lagna: lagna,
    house: house,
    stars: stars,
    text: text,
    colour: _colour[lord]!,
    number: _number[lord]!,
  );
}

/// All 12 lagna for a day, given Chandra's rashi that day.
List<DailyReading> dailyAll(int moonRashi) => [for (var l = 0; l < 12; l++) dailyForLagna(l, moonRashi)];

/// Personal reading: lagna (or Chandra rashi if time unknown) + tara bala.
DailyReading dailyPersonal(Horoscope h, int moonRashi, int moonNakath) {
  final base = dailyForLagna(h.firstHouseRashi, moonRashi);
  final t = taraOf(h.janmaNakath, moonNakath);
  final (name, good) = _tara[t - 1];
  final stars = (base.stars + (good == true ? 1 : good == false ? -1 : 0)).clamp(1, 5);
  final line = switch (good) {
    true => 'අද නැකත ඔබේ උපන් නැකතට "$name" නිසා සුබයි.',
    false => 'අද නැකත ඔබේ උපන් නැකතට "$name" නිසා වැදගත් කටයුතු කල් දමන්න.',
    null => 'අද ඔබේ උපන් නැකතයි ($name). සිත සන්සුන්ව තබා ගන්න.',
  };
  return DailyReading(
    lagna: base.lagna,
    house: base.house,
    stars: stars,
    text: base.text,
    colour: base.colour,
    number: base.number,
    taraText: line,
  );
}
