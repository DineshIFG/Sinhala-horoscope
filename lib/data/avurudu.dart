/// Sinhala and Tamil New Year (Avurudu) nekath, as the Department of
/// Cultural Affairs publishes them each year. Only data: add a new
/// [AvuruduYear] when the next sheet comes out (usually around August).
///
/// Times are Sri Lanka time. Leave [AvuruduItem.at] null for an item whose
/// time is not yet checked against the official sheet: the app then says
/// "time not yet published" instead of guessing.
library;

import '../i18n/lang.dart';
import '../palapala/remedies.dart' show L3;

String _l(L3 x) => tr(x.$1, x.$2, x.$3);

class AvuruduItem {
  const AvuruduItem({
    required this.key,
    required this.titleL,
    required this.day,
    this.at,
    this.until,
    this.colourL,
    this.directionL,
    this.stepsL,
  });

  final String key;
  final L3 titleL;

  /// The date (time part ignored).
  final DateTime day;

  /// Exact time, if published and checked.
  final DateTime? at;

  /// End of a period (punya kalaya).
  final DateTime? until;
  final L3? colourL, directionL, stepsL;

  String get title => _l(titleL);
  String? get colour => colourL == null ? null : _l(colourL!);
  String? get direction => directionL == null ? null : _l(directionL!);
  String? get steps => stepsL == null ? null : _l(stepsL!);
}

class AvuruduYear {
  const AvuruduYear({required this.year, required this.dawn, required this.items, required this.source});
  final int year;

  /// When the new year dawns (Sri Lanka time).
  final DateTime dawn;
  final List<AvuruduItem> items;

  /// Where the times come from.
  final String source;
}

/// Shaka 1949. Source: Department of Cultural Affairs sheet (2026-08-25),
/// as reported by Ada Derana and Newswire. Hearth lighting and first
/// transactions are left out until checked: the news reports disagree
/// (6.18 p.m. vs 8.18 p.m.).
final avurudu2027 = AvuruduYear(
  year: 2027,
  dawn: DateTime(2027, 4, 14, 15, 29),
  source: 'සංස්කෘතික කටයුතු දෙපාර්තමේන්තුව / Department of Cultural Affairs',
  items: [
    AvuruduItem(
      key: 'old_bath',
      titleL: ('පරණ අවුරුද්ද සඳහා ස්නානය', 'Bath for the old year', 'பழைய ஆண்டுக்கான ஸ்நானம்'),
      day: DateTime(2027, 4, 12),
      stepsL: ('දිවුල් කොළ යුෂ මිශ්‍ර නානු ගා ස්නානය කර, දවස පුරා ආගමික කටයුතුවල යෙදෙන්න.',
          'Bathe with herbal paste mixed with wood apple leaf juice, and spend the day on religious things.',
          'விளாம்பழ இலைச் சாறு கலந்த மூலிகைக் கலவையுடன் நீராடி, நாளை வழிபாட்டில் கழியுங்கள்.'),
    ),
    AvuruduItem(
      key: 'punya',
      titleL: ('පුණ්‍ය කාලය', 'Punya kalaya (neutral period)', 'புண்ணிய காலம்'),
      day: DateTime(2027, 4, 14),
      at: DateTime(2027, 4, 14, 9, 5),
      until: DateTime(2027, 4, 14, 21, 53),
      stepsL: ('පෙ.ව. 9.05 ට පෙර ආහාර පාන ගෙන, වැඩ නවත්වා ආගමික කටයුතුවල යෙදෙන්න.',
          'Eat before 9.05 a.m., stop all work and spend the time on religious things.',
          'காலை 9.05க்கு முன் உணவருந்தி, வேலைகளை நிறுத்தி வழிபாட்டில் ஈடுபடுங்கள்.'),
    ),
    AvuruduItem(
      key: 'dawn',
      titleL: ('අලුත් අවුරුද්ද උදාව', 'The New Year dawns', 'புத்தாண்டு பிறப்பு'),
      day: DateTime(2027, 4, 14),
      at: DateTime(2027, 4, 14, 15, 29),
    ),
    AvuruduItem(
      key: 'hearth',
      titleL: ('ආහාර පිසීම (ලිප ගිනි මෙලවීම)', 'Lighting the hearth (cooking)', 'அடுப்பு மூட்டுதல் (சமையல்)'),
      day: DateTime(2027, 4, 14),
      stepsL: ('කිරිබත් හා කැවිලි පිළියෙළ කරන්න.', 'Make milk rice and sweets.', 'பால் சோறு மற்றும் இனிப்புகள் செய்யுங்கள்.'),
    ),
    AvuruduItem(
      key: 'work',
      titleL: ('වැඩ ඇල්ලීම, ගනුදෙනු හා ආහාර අනුභවය', 'Starting work, first transaction and meal', 'வேலை தொடக்கம், கைவிசேஷம், உணவு'),
      day: DateTime(2027, 4, 14),
    ),
    AvuruduItem(
      key: 'head_oil',
      titleL: ('හිසතෙල් ගෑම', 'Anointing oil', 'தலைக்கு எண்ணெய் வைத்தல்'),
      day: DateTime(2027, 4, 17),
      at: DateTime(2027, 4, 17, 7, 4),
      colourL: ('නිල්', 'Blue', 'நீலம்'),
      directionL: ('උතුර', 'North', 'வடக்கு'),
      stepsL: ('හිසට කොහොඹ දළු ද පයට කරඳ කොළ ද තබා කොහොඹ පත්‍ර යුෂ මිශ්‍ර නානු ගා ස්නානය කරන්න.',
          'Neem leaves on the head, karanda leaves under the feet, then bathe with herbal oil mixed with neem juice.',
          'தலையில் வேப்பிலை, காலில் புங்கை இலை வைத்து, வேப்பஞ்சாறு கலந்த எண்ணெயுடன் நீராடுங்கள்.'),
    ),
    AvuruduItem(
      key: 'leave_work',
      titleL: ('රැකී රක්ෂා සඳහා පිටත්ව යාම', 'Leaving for work', 'வேலைக்குப் புறப்படுதல்'),
      day: DateTime(2027, 4, 21),
      at: DateTime(2027, 4, 21, 6, 15),
      colourL: ('කොළ', 'Green', 'பச்சை'),
      directionL: ('දකුණ', 'South', 'தெற்கு'),
      stepsL: ('කිරිබත් හා මුං ඇට කා දකුණු දිශාවට පිටත් වන්න.', 'Eat milk rice with mung beans, then set out facing south.',
          'பாசிப்பயறு கலந்த பால் சோறு உண்டு தெற்கு நோக்கிப் புறப்படுங்கள்.'),
    ),
  ],
);

final avuruduYears = [avurudu2027];

/// The Avurudu to show on [today]: from about 5 months before until 10 days
/// after its dawn (null outside that).
AvuruduYear? currentAvurudu(DateTime today) {
  for (final y in avuruduYears) {
    final d = y.dawn.difference(today).inDays;
    if (d <= 160 && d >= -10) return y;
  }
  return null;
}
