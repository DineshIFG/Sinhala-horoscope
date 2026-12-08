/// The app's look, chosen in Settings: colour theme and text size.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/lang.dart';

enum AppPalette {
  indigo('නිල්', 'Blue', 'நீலம்', Color(0xFF3F51B5), Color(0xFF3949AB), Color(0xFF1F2A6B)),
  teal('කොළ', 'Green', 'பச்சை', Color(0xFF00897B), Color(0xFF00897B), Color(0xFF00524A)),
  saffron('තැඹිලි', 'Saffron', 'காவி', Color(0xFFE8590C), Color(0xFFE8590C), Color(0xFFA63A06)),
  maroon('මෙරූන් (පරණ)', 'Maroon (classic)', 'மெரூன்', Color(0xFF7A1631), Color(0xFF7A1631), Color(0xFF3B0A18));

  const AppPalette(this.si, this.en, this.ta, this.seed, this.top, this.bottom);
  final String si, en, ta;
  final Color seed;

  /// Header gradient.
  final Color top, bottom;

  String get loc => tr(si, en, ta);
}

enum TextSize {
  small('කුඩා', 'Small', 'சிறியது', 0.86),
  normal('සාමාන්‍ය', 'Normal', 'சாதாரணம்', 0.93),
  large('ලොකු', 'Large', 'பெரியது', 1.05);

  const TextSize(this.si, this.en, this.ta, this.factor);
  final String si, en, ta;
  final double factor;

  String get loc => tr(si, en, ta);
}

class AppLook extends ChangeNotifier {
  AppLook._();
  static final AppLook instance = AppLook._();

  static const _kPalette = 'look_palette';
  static const _kText = 'look_text';
  static const _kChart = 'look_chart';

  AppPalette palette = AppPalette.indigo;
  TextSize textSize = TextSize.normal;

  /// South Indian (square) chart instead of the Sri Lankan one. Null = not
  /// chosen: South Indian when the app is in Tamil.
  bool? _south;
  bool get southChart => _south ?? LangController.instance.lang == Lang.ta;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    palette = AppPalette.values.firstWhere((x) => x.name == p.getString(_kPalette), orElse: () => AppPalette.indigo);
    textSize = TextSize.values.firstWhere((x) => x.name == p.getString(_kText), orElse: () => TextSize.normal);
    _south = p.getBool(_kChart);
    notifyListeners();
  }

  Future<void> set({AppPalette? palette, TextSize? textSize, bool? southChart}) async {
    final p = await SharedPreferences.getInstance();
    if (southChart != null) await p.setBool(_kChart, _south = southChart);
    if (palette != null) await p.setString(_kPalette, (this.palette = palette).name);
    if (textSize != null) await p.setString(_kText, (this.textSize = textSize).name);
    notifyListeners();
  }
}
