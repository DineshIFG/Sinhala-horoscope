/// Daily palapala ("අද දවසේ පලාපල") for the 12 lagna, and a personal
/// version for one horoscope. Based on where Chandra is today, counted from
/// the lagna (as Sri Lankan newspaper palapala do), plus the tara bala of
/// today's nakath for a personal chart. Pure Dart.
///
/// TODO(have the texts reviewed by an astrologer / a good Sinhala writer).
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../i18n/lang.dart';

String _trio((String, String, String) x) => tr(x.$1, x.$2, x.$3);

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

/// Chandra in each house from the lagna: (stars, Sinhala text).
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

/// The same texts in English.
const List<String> moonHouseTextEn = [
  'A light-hearted day. Look after your own matters and your health. Stay calm and avoid hasty decisions, and the day goes well.',
  'Spending may run high today. Choose your words with care. Listening to your family avoids trouble.',
  'Effort brings good results. Travel, calls and paperwork go well. Help comes from brothers, sisters and friends.',
  'You may feel restless. Take care at home and with vehicles. Check on your mother\'s health.',
  'Give time to studies and creative work. Look after the children. Better to put off big investments today.',
  'A day to overcome obstacles. Competition, disputes and problems at work turn in your favour.',
  'A happy day with your partner and associates. New meetings and deals can succeed.',
  'A slightly difficult day. Be careful when travelling or taking risks. Don\'t lend or borrow today; be patient.',
  'Advice from elders and teachers helps. Good for religious activities. Things may be a little slow, so be patient.',
  'You move ahead at work and in business. Your work is recognised. Important things can be started today.',
  'A day of gain and joy. Hopes come true; good news from friends.',
  'Spending and tiredness may rise. Rest well. Take care with secrets and important papers.',
];

/// The same texts in Tamil. TODO(have a Tamil speaker check these).
const List<String> moonHouseTextTa = [
  'மனம் லேசாக இருக்கும் நாள். உங்கள் சொந்த காரியங்களிலும் ஆரோக்கியத்திலும் கவனம் செலுத்துங்கள். அவசர முடிவுகள் வேண்டாம்.',
  'செலவுகள் அதிகரிக்கலாம். பேச்சில் கவனமாக இருங்கள். குடும்பத்தினரின் கருத்துக்களைக் கேட்பது பிரச்சினைகளைக் குறைக்கும்.',
  'முயற்சிக்கு நல்ல பலன் கிடைக்கும் நாள். பயணம், தொலைபேசி, கடித காரியங்கள் வெற்றி. சகோதரர்கள், நண்பர்களின் உதவி கிடைக்கும்.',
  'மனதில் அமைதியின்மை ஏற்படலாம். வீட்டிலும் வாகனங்களிலும் கவனம் தேவை. தாயின் ஆரோக்கியத்தைக் கவனியுங்கள்.',
  'கல்வி, படைப்புப் பணிகளுக்கு நேரம் ஒதுக்குங்கள். பிள்ளைகளைக் கவனியுங்கள். பெரிய முதலீடுகளை இன்று தள்ளிப்போடுவது நல்லது.',
  'தடைகளை வெல்லும் நாள். போட்டி, வழக்கு, வேலைப் பிரச்சினைகள் உங்களுக்குச் சாதகமாக முடியும்.',
  'வாழ்க்கைத் துணை, பங்காளிகளுடன் மகிழ்ச்சியான நாள். புதிய சந்திப்புகள், ஒப்பந்தங்கள் வெற்றி பெறலாம்.',
  'சற்று கடினமான நாள். பயணத்திலும் ஆபத்தான காரியங்களிலும் கவனம். இன்று கடன் கொடுக்கவோ வாங்கவோ வேண்டாம்; பொறுமையாக இருங்கள்.',
  'பெரியோர், ஆசிரியர்களின் அறிவுரை பயனளிக்கும். ஆன்மீக காரியங்களுக்கு நல்லது. சிறு தாமதம் இருக்கலாம், பொறுமை தேவை.',
  'வேலையிலும் வியாபாரத்திலும் முன்னேற்றம். உங்கள் உழைப்புக்கு அங்கீகாரம் கிடைக்கும். முக்கிய காரியங்களை இன்று தொடங்கலாம்.',
  'லாபமும் மகிழ்ச்சியும் தரும் நாள். எதிர்பார்ப்புகள் நிறைவேறும்; நண்பர்களிடமிருந்து நல்ல செய்தி.',
  'செலவும் களைப்பும் அதிகரிக்கலாம். நன்றாக ஓய்வெடுங்கள். ரகசியங்கள், முக்கிய ஆவணங்களில் கவனம்.',
];

/// Lucky colour by the lord of the lagna: (si, en, ta).
const Map<Graha, (String, String, String)> _colour = {
  Graha.ravi: ('තැඹිලි', 'orange', 'ஆரஞ்சு'),
  Graha.chandra: ('සුදු', 'white', 'வெள்ளை'),
  Graha.kuja: ('රතු', 'red', 'சிவப்பு'),
  Graha.budha: ('කොළ', 'green', 'பச்சை'),
  Graha.guru: ('කහ', 'yellow', 'மஞ்சள்'),
  Graha.shukra: ('ලා නිල්', 'light blue', 'வெளிர் நீலம்'),
  Graha.shani: ('තද නිල්', 'dark blue', 'கரு நீலம்'),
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
    text: tr(text, moonHouseTextEn[house - 1], moonHouseTextTa[house - 1]),
    colour: _trio(_colour[lord]!),
    number: _number[lord]!,
  );
}

/// All 12 lagna for a day, given Chandra's rashi that day.
List<DailyReading> dailyAll(int moonRashi) => [for (var l = 0; l < 12; l++) dailyForLagna(l, moonRashi)];

/// Personal reading: lagna (or Chandra rashi if time unknown) + tara bala.
DailyReading dailyPersonal(Horoscope h, int moonRashi, int moonNakath) {
  final base = dailyForLagna(h.firstHouseRashi, moonRashi);
  final t = taraOf(h.janmaNakath, moonNakath);
  final (_, good) = _tara[t - 1];
  final stars = (base.stars + (good == true ? 1 : good == false ? -1 : 0)).clamp(1, 5);
  final line = switch (good) {
    true => tr('අද නැකත ඔයාගේ උපන් නැකතට ගැළපෙනවා. හොඳ දවසක්.', 'Today\'s star suits your birth star. A good day.',
        'இன்றைய நட்சத்திரம் உங்கள் ஜன்ம நட்சத்திரத்துக்கு ஏற்றது. நல்ல நாள்.'),
    false => tr('අද නැකත ඔයාගේ උපන් නැකතට ගැළපෙන්නේ නැහැ. වැදගත් වැඩ පුළුවන් නම් වෙන දවසකට දාන්න.',
        'Today\'s star does not suit your birth star. Move important work to another day if you can.',
        'இன்றைய நட்சத்திரம் உங்கள் நட்சத்திரத்துக்கு ஏற்றதல்ல. முக்கிய காரியங்களை முடிந்தால் வேறு நாளுக்கு மாற்றுங்கள்.'),
    null => tr('අද ඔයාගේ උපන් නැකත යෙදෙන දවසයි. සිත සන්සුන්ව තියාගන්න.', 'Today is your birth star day. Keep calm.',
        'இன்று உங்கள் ஜன்ம நட்சத்திர நாள். மனதை அமைதியாக வைத்திருங்கள்.'),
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
