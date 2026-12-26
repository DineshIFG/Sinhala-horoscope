import '../i18n/lang.dart';
import '../palapala/analysis.dart';

/// What a chat message is asking about.
///
/// Keyword rules: Sinhala words match anywhere in the text (so inflected
/// forms like රැකියාවක් still hit). Latin (Singlish/English) words match the
/// start of a word, so "rassawak" hits "rassa"; a word ending in `!` must
/// match a whole word, so short words like "dan" don't hit "danna".
/// Words with a space match as a phrase.
enum ChatIntent {
  career('මට රැකියාව ගැන කියන්න', en: 'How is my career?', ta: 'என் வேலை எப்படி?', LifeArea.career, [
    'வேலை', 'தொழில்', 'வியாபார',
    'රැකියා', 'රස්සා', 'රස්සාව', 'ජොබ්', 'වෘත්ති', 'ව්‍යාපාර', 'උසස්වීම', 'ප්‍රමෝෂන්',
    'rassa', 'job', 'work', 'career', 'business', 'wyapara', 'vyapara', 'promotion',
    'office', 'wada!',
  ]),
  marriage('මගේ විවාහය කවදාද?', en: 'When will I marry?', ta: 'என் திருமணம் எப்போது?', LifeArea.marriage, [
    'திருமண', 'காதல்', 'கல்யாண',
    'විවාහ', 'කසාද', 'බඳින', 'බැඳ', 'ආදර', 'පෙම්', 'සහකරු', 'සහකාරි', 'යාළු',
    'kasad', 'kasaad', 'wiwaha', 'vivaha', 'wedding', 'marriage', 'marry', 'married',
    'bandi', 'bendi', 'adara', 'love', 'pem', 'girlfriend', 'boyfriend', 'partner',
  ]),
  finance('මගේ සල්ලි තත්ත්වය කොහොමද?', en: 'How is my money?', ta: 'என் பண நிலை எப்படி?', LifeArea.finance, [
    'பண', 'கடன்', 'சேமிப்பு',
    'සල්ලි', 'මුදල්', 'ආදායම', 'ධන', 'ණය', 'ඉතිරි', 'ලොතරැ', 'වත්කම', 'ගෙයක්', 'ඉඩම',
    'salli', 'money', 'mudal', 'finance', 'income', 'loan', 'naya', 'dhana', 'rich',
    'lottery', 'idam', 'savings',
  ]),
  education('මගේ අධ්‍යාපනය කොහොමද?', en: 'How are my studies?', ta: 'என் கல்வி எப்படி?', LifeArea.education, [
    'கல்வி', 'படிப்பு', 'தேர்வு',
    'අධ්‍යාපන', 'ඉගෙන', 'විභාග', 'පාඩම්', 'පාසල', 'ඉස්කෝල', 'කැම්පස්', 'විශ්වවිද්‍යාල', 'උපාධි',
    'igena', 'iganee', 'exam', 'study', 'studies', 'school', 'iskol', 'campus',
    'university', 'degree', 'wibhaga', 'vibhaga', 'padam', 'education', 'a/l', 'o/l',
  ]),
  health('මගේ සෞඛ්‍යය කොහොමද?', en: 'How is my health?', ta: 'என் ஆரோக்கியம் எப்படி?', LifeArea.health, [
    'ஆரோக்கிய', 'நோய்', 'உடல்நல',
    'සෞඛ්‍ය', 'සනීප', 'ලෙඩ', 'රෝග', 'අසනීප', 'ශරීර', 'ආයු',
    'health', 'sanipa', 'saneepa', 'asanipa', 'leda', 'ledak', 'sick', 'disease',
    'rogi', 'roga', 'ayu!',
  ]),
  rahu('අද රාහු කාලය කීයටද?', en: 'When is Rahu kalam today?', ta: 'இன்று ராகு காலம் எப்போது?', null, [
    'රාහු', 'රාහු කාල', 'rahu', 'raahu', 'rahu kal', 'ராகு', 'ராகு கால',
  ], daily: true),
  goodDay('අලුත් වැඩක් පටන් ගන්න හොඳ දවස කවදාද?', en: 'Which day is good to start something?', ta: 'புதிய வேலை தொடங்க நல்ல நாள் எது?', null, [
    'හොඳ දවස', 'සුබ දවස', 'පටන් ගන්න', 'හොඳ දිනය', 'hoda dawas', 'honda dawas', 'suba dawas', 'patan ganna',
    'good day', 'lucky day', 'start something', 'நல்ல நாள்', 'தொடங்க',
  ], daily: true),
  tomorrow('හෙට මට කොහොමද?', en: 'How is tomorrow for me?', ta: 'நாளை எனக்கு எப்படி?', null, [
    'හෙට', 'heta', 'tomorrow', 'நாளை',
  ], daily: true),
  today('අද මට කොහොමද?', en: 'How is today for me?', ta: 'இன்று எனக்கு எப்படி?', null, [
    'අද දවස', 'අද මට', 'අද කොහොමද', 'ada!', 'today', 'இன்று',
  ], daily: true),
  now('මේ කාලය මට කොහොමද?', en: 'How is this period for me?', ta: 'இந்தக் காலம் எனக்கு எப்படி?', null, [
    'இந்தக் காலம்', 'தசை', 'period',
    'දැන්', 'අවුරුද්ද', 'අවුරුද්දේ', 'මේ කාලය', 'කාලය', 'දශාව', 'ශනි', 'ගුරු', 'ලබන',
    'dan!', 'den!', 'awurud', 'avurud', 'year', 'kalaya', 'kaalaya', 'dasha', 'shani',
    'erashtaka', 'now!', 'labana',
  ]),
  me('මම කොහොමද කෙනෙක්ද?', en: 'What kind of person am I?', ta: 'நான் எப்படிப்பட்டவர்?', null, [
    'குணம்', 'நான் எப்படி', 'about me',
    'මම කොහොමද', 'ගතිගුණ', 'ගති ගුණ', 'චරිත', 'ලග්න', 'නැකත', 'පෞරුෂ',
    'mama kohomada', 'gathi', 'charith', 'character', 'personality', 'lagna',
    'nakath', 'nature',
  ]),
  greeting('', null, [
    'ආයුබෝවන්', 'හලෝ', 'හායි', 'hello', 'hi!', 'hey!', 'ayubowan', 'hai!',
  ]),
  help('', null, ['උදව්', 'help', 'udaw', 'udav', 'mokakda karanne']);

  const ChatIntent(this._si, this.area, this.keywords, {String en = '', String ta = '', this.daily = false})
      : _en = en,
        _ta = ta;

  final String _si, _en, _ta;

  /// Question shown on the suggestion buttons (empty for small talk).
  String get question => tr(_si, _en, _ta);

  /// About a day, not about the birth chart alone.
  final bool daily;

  /// What people often ask next.
  List<ChatIntent> get followUps => switch (this) {
        career => [finance, now, goodDay],
        marriage => [now, me, finance],
        finance => [career, now, goodDay],
        education => [career, goodDay, now],
        health => [today, now, me],
        today => [tomorrow, rahu, goodDay],
        tomorrow => [goodDay, rahu, now],
        rahu => [goodDay, today, tomorrow],
        goodDay => [rahu, tomorrow, career],
        now => [career, finance, marriage],
        me => [career, marriage, now],
        _ => [today, career, marriage],
      };

  /// Life area this topic covers, if any.
  final LifeArea? area;

  final List<String> keywords;
}

final _split = RegExp(r'[\s,.!?;:()"“”‘’]+');
final _latin = RegExp('[a-z]');

/// Best matching topic for [text], or null when nothing matches.
/// On a tie the earlier topic wins, so life areas beat the general "now".
ChatIntent? detectIntent(String text) {
  final norm = text.toLowerCase().trim();
  if (norm.isEmpty) return null;
  final tokens = norm.split(_split).where((t) => t.isNotEmpty).toList();
  final joined = tokens.join(' ');

  bool hit(String k) {
    if (k.contains(' ') || !_latin.hasMatch(k)) return joined.contains(k);
    if (k.endsWith('!')) {
      final w = k.substring(0, k.length - 1);
      return tokens.contains(w);
    }
    return tokens.any((t) => t.startsWith(k));
  }

  ChatIntent? best;
  var bestScore = 0;
  for (final i in ChatIntent.values) {
    final score = i.keywords.where(hit).length;
    if (score > bestScore) {
      best = i;
      bestScore = score;
    }
  }
  return best;
}
