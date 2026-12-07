/// Baby name letters (නාම අක්ෂර): the first letter of a name that suits
/// the Chandra nakath and pada of birth. Same 108-letter table used across
/// Sri Lanka and India (one syllable for each pada). Pure Dart.
///
/// TODO(confirm with an astrologer): a few Sri Lankan lithas use other
/// letters for Muwasirasa, Ada and Suwana.
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';

/// Index = nakath (0 Aswida .. 26 Revathi), then pada 1..4.
const List<List<String>> nameLetters = [
  ['චු', 'චේ', 'චෝ', 'ල'], // Aswida
  ['ලි', 'ලු', 'ලේ', 'ලෝ'], // Berana
  ['අ', 'ඉ', 'උ', 'එ'], // Kethi
  ['ඔ', 'ව', 'වි', 'වු'], // Rehena
  ['වේ', 'වෝ', 'ක', 'කි'], // Muwasirasa
  ['කු', 'ඝ', 'ඞ', 'ඡ'], // Ada
  ['කේ', 'කෝ', 'හ', 'හි'], // Punawasa
  ['හු', 'හේ', 'හෝ', 'ඩ'], // Pusha
  ['ඩි', 'ඩු', 'ඩේ', 'ඩෝ'], // Aslisa
  ['ම', 'මි', 'මු', 'මේ'], // Ma
  ['මෝ', 'ට', 'ටි', 'ටු'], // Puwapal
  ['ටේ', 'ටෝ', 'ප', 'පි'], // Uthrapal
  ['පු', 'ෂ', 'ණ', 'ඨ'], // Hatha
  ['පේ', 'පෝ', 'ර', 'රි'], // Sitha
  ['රු', 'රේ', 'රෝ', 'ත'], // Saa
  ['ති', 'තු', 'තේ', 'තෝ'], // Wisa
  ['න', 'නි', 'නු', 'නේ'], // Anura
  ['නෝ', 'ය', 'යි', 'යු'], // Deta
  ['යේ', 'යෝ', 'භ', 'භි'], // Mula
  ['භු', 'ධ', 'ඵ', 'ඪ'], // Puwasala
  ['භේ', 'භෝ', 'ජ', 'ජි'], // Uthrasala
  ['ඛි', 'ඛු', 'ඛේ', 'ඛෝ'], // Suwana
  ['ග', 'ගි', 'ගු', 'ගේ'], // Denata
  ['ගෝ', 'ස', 'සි', 'සු'], // Siyawasa
  ['සේ', 'සෝ', 'ද', 'දි'], // Puwaputupa
  ['දු', 'ථ', 'ඣ', 'ඤ'], // Uthraputupa
  ['දේ', 'දෝ', 'ච', 'චි'], // Revathi
];

/// Plain letters that sound close to a rarely used letter, so parents have
/// something practical to choose from (e.g. ඞ is hardly used to start a name).
const Map<String, String> _closeLetters = {
  'ඞ': 'ඟ / ග',
  'ඣ': 'ජ',
  'ඤ': 'ඥ / න',
  'ඪ': 'ඩ / ද',
  'ඨ': 'ට / ත',
  'ණ': 'න',
  'ඵ': 'ප / ෆ',
  'ථ': 'ත',
  'ඛ': 'ක',
  'ඛි': 'කි',
  'ඛු': 'කු',
  'ඛේ': 'කේ',
  'ඛෝ': 'කෝ',
  'ඝ': 'ග',
  'ඡ': 'ච',
  'ෂ': 'ශ / ස',
};

class NameLetters {
  const NameLetters({required this.nakath, required this.pada});
  final int nakath;
  final int pada;

  /// The letter of the birth pada: the best first letter.
  String get main => nameLetters[nakath][pada - 1];

  /// All four letters of the nakath (also used when the pada is uncertain).
  List<String> get all => nameLetters[nakath];

  /// Easier letters that sound like [main], if it is a rare letter.
  String? get close => _closeLetters[main];
}

NameLetters nameLettersFor(Horoscope h) =>
    NameLetters(nakath: h.janmaNakath, pada: h.janmaPada);

String nameLettersSi(NameLetters n) =>
    '${nakathSi[n.nakath]} නැකතේ ${n.pada} වන පාදයට ගැළපෙන නමේ මුල් අකුර "${n.main}" යි.'
    '${n.close != null ? ' (ඒ ශබ්දයට ළඟ "${n.close}" අකුරු ද පාවිච්චි කළ හැක.)' : ''}'
    ' මේ නැකතේ අනෙක් පාදවල අකුරු: ${n.all.join(', ')}.';
