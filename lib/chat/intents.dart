import '../palapala/analysis.dart';

/// What a chat message is asking about.
///
/// Keyword rules: Sinhala words match anywhere in the text (so inflected
/// forms like රැකියාවක් still hit). Latin (Singlish/English) words match the
/// start of a word, so "rassawak" hits "rassa"; a word ending in `!` must
/// match a whole word, so short words like "dan" don't hit "danna".
/// Words with a space match as a phrase.
enum ChatIntent {
  career('මට රැකියාව ගැන කියන්න', LifeArea.career, [
    'රැකියා', 'රස්සා', 'රස්සාව', 'ජොබ්', 'වෘත්ති', 'ව්‍යාපාර', 'උසස්වීම', 'ප්‍රමෝෂන්',
    'rassa', 'job', 'work', 'career', 'business', 'wyapara', 'vyapara', 'promotion',
    'office', 'wada!',
  ]),
  marriage('මගේ විවාහය කවදාද?', LifeArea.marriage, [
    'විවාහ', 'කසාද', 'බඳින', 'බැඳ', 'ආදර', 'පෙම්', 'සහකරු', 'සහකාරි', 'යාළු',
    'kasad', 'kasaad', 'wiwaha', 'vivaha', 'wedding', 'marriage', 'marry', 'married',
    'bandi', 'bendi', 'adara', 'love', 'pem', 'girlfriend', 'boyfriend', 'partner',
  ]),
  finance('මගේ සල්ලි තත්ත්වය කොහොමද?', LifeArea.finance, [
    'සල්ලි', 'මුදල්', 'ආදායම', 'ධන', 'ණය', 'ඉතිරි', 'ලොතරැ', 'වත්කම', 'ගෙයක්', 'ඉඩම',
    'salli', 'money', 'mudal', 'finance', 'income', 'loan', 'naya', 'dhana', 'rich',
    'lottery', 'idam', 'savings',
  ]),
  education('මගේ අධ්‍යාපනය කොහොමද?', LifeArea.education, [
    'අධ්‍යාපන', 'ඉගෙන', 'විභාග', 'පාඩම්', 'පාසල', 'ඉස්කෝල', 'කැම්පස්', 'විශ්වවිද්‍යාල', 'උපාධි',
    'igena', 'iganee', 'exam', 'study', 'studies', 'school', 'iskol', 'campus',
    'university', 'degree', 'wibhaga', 'vibhaga', 'padam', 'education', 'a/l', 'o/l',
  ]),
  health('මගේ සෞඛ්‍යය කොහොමද?', LifeArea.health, [
    'සෞඛ්‍ය', 'සනීප', 'ලෙඩ', 'රෝග', 'අසනීප', 'ශරීර', 'ආයු',
    'health', 'sanipa', 'saneepa', 'asanipa', 'leda', 'ledak', 'sick', 'disease',
    'rogi', 'roga', 'ayu!',
  ]),
  now('මේ කාලය මට කොහොමද?', null, [
    'දැන්', 'අවුරුද්ද', 'අවුරුද්දේ', 'මේ කාලය', 'කාලය', 'දශාව', 'ශනි', 'ගුරු', 'ලබන',
    'dan!', 'den!', 'awurud', 'avurud', 'year', 'kalaya', 'kaalaya', 'dasha', 'shani',
    'erashtaka', 'now!', 'labana',
  ]),
  me('මම කොහොමද කෙනෙක්ද?', null, [
    'මම කොහොමද', 'ගතිගුණ', 'ගති ගුණ', 'චරිත', 'ලග්න', 'නැකත', 'පෞරුෂ',
    'mama kohomada', 'gathi', 'charith', 'character', 'personality', 'lagna',
    'nakath', 'nature',
  ]),
  greeting('', null, [
    'ආයුබෝවන්', 'හලෝ', 'හායි', 'hello', 'hi!', 'hey!', 'ayubowan', 'hai!',
  ]),
  help('', null, ['උදව්', 'help', 'udaw', 'udav', 'mokakda karanne']);

  const ChatIntent(this.question, this.area, this.keywords);

  /// Sinhala question shown on the suggestion buttons (empty for small talk).
  final String question;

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
