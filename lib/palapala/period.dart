/// "සතිය / මාසය": the daily reading of one horoscope for the next 7 or 30
/// days, with the best days and the days to be careful, in plain words.
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../i18n/lang.dart';
import 'daily.dart';

class DayScore {
  const DayScore(this.day, this.stars);
  final DateTime day;

  /// 1..5, as in [dailyPersonal].
  final int stars;
}

class PeriodOutlook {
  const PeriodOutlook(this.days);
  final List<DayScore> days;

  /// The best 4-5 star days (at most 5), in date order.
  List<DayScore> get best {
    final top = ([...days.where((d) => d.stars >= 4)]..sort((a, b) => b.stars.compareTo(a.stars))).take(5).toList();
    return top..sort((a, b) => a.day.compareTo(b.day));
  }

  /// 1-2 star days, in date order.
  List<DayScore> get careful => days.where((d) => d.stars <= 2).toList();

  double get average => days.isEmpty ? 0 : days.map((d) => d.stars).reduce((a, b) => a + b) / days.length;

  /// One plain sentence about the whole period.
  String get summary {
    final good = days.where((d) => d.stars >= 4).length;
    final bad = careful.length;
    final week = days.length <= 7;
    if (average >= 3.6) {
      return tr(week ? 'මේ සතිය පොදුවේ හොඳයි. වැදගත් වැඩ හොඳ දවස්වලට දාගන්න.' : 'මේ මාසය පොදුවේ හොඳයි. හොඳ දවස් $good ක් තියෙනවා.',
          week ? 'A good week overall. Put important work on the good days.' : 'A good month overall, with $good good days.',
          week ? 'இந்த வாரம் பொதுவாக நல்லது. முக்கிய வேலைகளை நல்ல நாட்களில் செய்யுங்கள்.' : 'இந்த மாதம் பொதுவாக நல்லது. $good நல்ல நாட்கள் உள்ளன.');
    }
    if (average < 2.6) {
      return tr(week ? 'මේ සතිය ටිකක් පරිස්සමෙන් ඉන්න ඕනෑ. අලුත් දේවල් පටන් ගන්න හොඳම දවස් බලලා කරන්න.' : 'මේ මාසයේ පරිස්සම් වෙන්න ඕනෑ දවස් $bad ක් තියෙනවා. ලොකු තීරණ හොඳ දවස්වලට දාන්න.',
          week ? 'Take a little care this week. Start new things only on the best days.' : 'This month has $bad days to be careful. Keep big decisions for the good days.',
          week ? 'இந்த வாரம் சற்று கவனமாக இருங்கள். புதியவற்றை நல்ல நாட்களில் மட்டும் தொடங்குங்கள்.' : 'இந்த மாதம் $bad கவனமான நாட்கள் உள்ளன. பெரிய முடிவுகளை நல்ல நாட்களில் எடுங்கள்.');
    }
    return tr(week ? 'මේ සතිය හොඳ නරක දෙකම තියෙන සාමාන්‍ය සතියක්.' : 'මේ මාසය සාමාන්‍යයි: හොඳ දවස් $good යි, පරිස්සම් වෙන්න ඕනෑ දවස් $bad යි.',
        week ? 'An ordinary week with some good and some weaker days.' : 'An ordinary month: $good good days and $bad days to be careful.',
        week ? 'நல்லதும் சுமாரும் கலந்த சாதாரண வாரம்.' : 'சாதாரண மாதம்: $good நல்ல நாட்கள், $bad கவனமான நாட்கள்.');
  }
}

/// The next [count] days from [from] (a local date) for [h].
PeriodOutlook periodOutlook(Horoscope h, DateTime from, int count, PositionsAt pos) {
  final out = <DayScore>[];
  for (var i = 0; i < count; i++) {
    final d = DateTime(from.year, from.month, from.day + i);
    final noon = pos(DateTime.utc(d.year, d.month, d.day, 6, 30));
    final moon = noon[Graha.chandra]!;
    out.add(DayScore(d, dailyPersonal(h, rashiOf(moon), nakathOf(moon)).stars));
  }
  return PeriodOutlook(out);
}
