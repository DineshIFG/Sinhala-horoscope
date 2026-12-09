/// App language: Sinhala (default), English or Tamil. Only the menus,
/// buttons and names (rashi, nakath, graha, days, months) change; the
/// palapala text stays in Sinhala.
library;

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/constants.dart';

enum Lang {
  si('සිංහල'),
  en('English'),
  ta('தமிழ்');

  const Lang(this.label);
  final String label;
}

class LangController extends ChangeNotifier {
  LangController._();
  static final LangController instance = LangController._();
  static const _key = 'app_lang';
  static const _kChosen = 'lang_chosen';

  Lang _lang = Lang.si;
  Lang get lang => _lang;

  bool _chosen = true;

  /// False on the very first start, until the user picks a language on the
  /// first-launch screen. Users who already set a language count as chosen.
  bool get chosen => _chosen;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final saved = Lang.values.where((l) => l.name == p.getString(_key)).firstOrNull;
    _chosen = (p.getBool(_kChosen) ?? false) || saved != null;
    _lang = saved ?? (_chosen ? Lang.si : deviceLang());
    notifyListeners();
  }

  Future<void> set(Lang l) async {
    _lang = l;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(_key, l.name);
  }

  /// Saves the language picked on the first-launch screen; the app then
  /// moves on to the home screen.
  Future<void> choose(Lang l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, l.name);
    await p.setBool(_kChosen, true);
    _lang = l;
    _chosen = true;
    notifyListeners();
  }

  /// The phone's own language if the app has it, else Sinhala.
  static Lang deviceLang([List<Locale>? locales]) {
    for (final loc in locales ?? PlatformDispatcher.instance.locales) {
      final l = Lang.values.where((l) => l.name == loc.languageCode).firstOrNull;
      if (l != null) return l;
    }
    return Lang.si;
  }

  @visibleForTesting
  void setForTest(Lang l, {bool chosen = true}) {
    _lang = l;
    _chosen = chosen;
  }
}

Lang get lang => LangController.instance.lang;

/// Picks the text for the current language.
String tr(String si, String en, String ta) => switch (lang) {
      Lang.si => si,
      Lang.en => en,
      Lang.ta => ta,
    };

const List<String> _rashiEn = [
  'Mesha', 'Vrishabha', 'Mithuna', 'Kataka', 'Simha', 'Kanya',
  'Tula', 'Vrischika', 'Dhanu', 'Makara', 'Kumbha', 'Meena',
];
const List<String> _rashiTa = [
  'மேஷம்', 'ரிஷபம்', 'மிதுனம்', 'கடகம்', 'சிம்மம்', 'கன்னி',
  'துலாம்', 'விருச்சிகம்', 'தனுசு', 'மகரம்', 'கும்பம்', 'மீனம்',
];
const List<String> _nakathEn = [
  'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha',
  'Magha', 'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha',
  'Jyeshtha', 'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha',
  'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
];
const List<String> _nakathTa = [
  'அஸ்வினி', 'பரணி', 'கிருத்திகை', 'ரோகிணி', 'மிருகசீரிடம்', 'திருவாதிரை', 'புனர்பூசம்', 'பூசம்', 'ஆயில்யம்',
  'மகம்', 'பூரம்', 'உத்திரம்', 'அஸ்தம்', 'சித்திரை', 'சுவாதி', 'விசாகம்', 'அனுஷம்', 'கேட்டை', 'மூலம்',
  'பூராடம்', 'உத்திராடம்', 'திருவோணம்', 'அவிட்டம்', 'சதயம்', 'பூரட்டாதி', 'உத்திரட்டாதி', 'ரேவதி',
];
const List<String> _weekdaySi = [
  '', 'සඳුදා', 'අඟහරුවාදා', 'බදාදා', 'බ්‍රහස්පතින්දා', 'සිකුරාදා', 'සෙනසුරාදා', 'ඉරිදා',
];
const List<String> _weekdayEn = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const List<String> _weekdayTa = ['', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'];
const List<String> _monthSi = [
  'ජනවාරි', 'පෙබරවාරි', 'මාර්තු', 'අප්‍රේල්', 'මැයි', 'ජූනි',
  'ජූලි', 'අගෝස්තු', 'සැප්තැම්බර්', 'ඔක්තෝබර්', 'නොවැම්බර්', 'දෙසැම්බර්',
];
const List<String> _monthEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> _monthTa = [
  'ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்',
  'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்',
];

/// Rashi names in the current language (index 0 Mesha .. 11 Meena).
List<String> get rashiL => switch (lang) { Lang.si => rashiSi, Lang.en => _rashiEn, Lang.ta => _rashiTa };

/// Nakath names in the current language (index 0 .. 26).
List<String> get nakathL => switch (lang) { Lang.si => nakathSi, Lang.en => _nakathEn, Lang.ta => _nakathTa };

/// Weekday names, index = DateTime.weekday (1 Monday .. 7 Sunday).
List<String> get weekdayL => switch (lang) { Lang.si => _weekdaySi, Lang.en => _weekdayEn, Lang.ta => _weekdayTa };

/// Month names, index 0 = January.
List<String> get monthL => switch (lang) { Lang.si => _monthSi, Lang.en => _monthEn, Lang.ta => _monthTa };

const Map<Graha, (String, String, String, String)> _graha = {
  // en, en short, ta, ta short
  Graha.ravi: ('Sun', 'Su', 'சூரியன்', 'சூ'),
  Graha.chandra: ('Moon', 'Mo', 'சந்திரன்', 'சந்'),
  Graha.kuja: ('Mars', 'Ma', 'செவ்வாய்', 'செ'),
  Graha.budha: ('Mercury', 'Me', 'புதன்', 'பு'),
  Graha.guru: ('Jupiter', 'Ju', 'குரு', 'கு'),
  Graha.shukra: ('Venus', 'Ve', 'சுக்கிரன்', 'சுக்'),
  Graha.shani: ('Saturn', 'Sa', 'சனி', 'சனி'),
  Graha.rahu: ('Rahu', 'Ra', 'ராகு', 'ரா'),
  Graha.ketu: ('Ketu', 'Ke', 'கேது', 'கே'),
};

extension GrahaLang on Graha {
  /// Name in the current language.
  String get loc => switch (lang) { Lang.si => si, Lang.en => _graha[this]!.$1, Lang.ta => _graha[this]!.$3 };

  /// Short label for the kendaraya in the current language.
  String get shortLoc =>
      switch (lang) { Lang.si => short, Lang.en => _graha[this]!.$2, Lang.ta => _graha[this]!.$4 };
}

const Map<String, (String, String)> _porondamNames = {
  'nakath': ('Nakshatra', 'நட்சத்திரம்'),
  'gana': ('Gana', 'கணம்'),
  'mahendra': ('Mahendra', 'மகேந்திரம்'),
  'stree_deergha': ('Stree Deergha', 'ஸ்திரீ தீர்க்கம்'),
  'yoni': ('Yoni', 'யோனி'),
  'rashi': ('Rashi', 'ராசி'),
  'rashyadhipathi': ('Rashi lord', 'ராசி அதிபதி'),
  'vashya': ('Vashya', 'வசியம்'),
  'rajju': ('Rajju', 'ரஜ்ஜு'),
  'vedha': ('Vedha', 'வேதை'),
  'varna': ('Varna', 'வர்ணம்'),
  'nadi': ('Nadi', 'நாடி'),
  'gothra': ('Gothra', 'கோத்திரம்'),
  'dina': ('Dina (weekday)', 'தினம் (கிழமை)'),
  'vruksha': ('Vruksha (tree)', 'விருட்சம்'),
  'ayush': ('Ayush', 'ஆயுள்'),
  'pakshi': ('Pakshi (bird)', 'பட்சி'),
  'bhootha': ('Bhootha (element)', 'பூதம்'),
  'linga': ('Linga', 'லிங்கம்'),
  'papa': ('Papa (malefics)', 'பாபம் (கிரக தோஷம்)'),
};

/// Porondam name for a porondam key, in the current language.
String porondamNameL(String key, String si) {
  final n = _porondamNames[key];
  if (n == null) return si;
  return tr(si, '${n.$1} porondam', '${n.$2} பொருத்தம்');
}
