/// What the questions page needs to answer about a day: today, tomorrow,
/// Rahu kalaya and the next good day to start something.
library;

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../i18n/lang.dart';
import '../palapala/daily.dart';

class ChatDay {
  const ChatDay({required this.h, required this.today, required this.pos});
  final Horoscope h;

  /// Local date.
  final DateTime today;
  final PositionsAt pos;

  static const _place = LithaPlace();

  DateTime _plus(int n) => DateTime(today.year, today.month, today.day + n);

  DailyReading reading(DateTime d) {
    final moon = pos(DateTime.utc(d.year, d.month, d.day, 6, 30))[Graha.chandra]!;
    return dailyPersonal(h, rashiOf(moon), nakathOf(moon), day: d);
  }

  String _date(DateTime d) => '${monthL[d.month - 1]} ${d.day} (${weekdayL[d.weekday]})';
  String _span(TimeSpan s) => '${hm(_place, s.start)} - ${hm(_place, s.end)}';

  /// Answer for [offset] days from today.
  String day(int offset) {
    final d = _plus(offset);
    final r = reading(d);
    return [
      '${_date(d)}  ${'★' * r.stars}${'☆' * (5 - r.stars)}',
      r.text,
      if (r.taraText != null && offset == 0) r.taraText!,
      [for (final a in r.areas) '${a.area.loc}: ${a.text}'].join('\n'),
    ].join('\n\n');
  }

  String rahu() {
    final a = panchanga(today, pos), b = panchanga(_plus(1), pos);
    return [
      tr('අද රාහු කාලය ${_span(a.rahuKalaya)}.', 'Rahu kalam today: ${_span(a.rahuKalaya)}.', 'இன்று ராகு காலம்: ${_span(a.rahuKalaya)}.'),
      tr('හෙට රාහු කාලය ${_span(b.rahuKalaya)}.', 'Tomorrow: ${_span(b.rahuKalaya)}.', 'நாளை: ${_span(b.rahuKalaya)}.'),
      tr('මේ වෙලාවේ අලුත් වැඩක් පටන් ගන්න එපා. වෙලාවල් කොළඹට අනුවයි.', 'Don\'t start new work in this time. Times are for Colombo.',
          'இந்த நேரத்தில் புதிய வேலை தொடங்காதீர்கள். கொழும்பு நேரம்.'),
    ].join('\n');
  }

  /// The next days (up to three in two weeks) that are good both in the litha
  /// and for this person.
  String goodDays() {
    final lines = <String>[];
    for (var i = 0; i < 14 && lines.length < 3; i++) {
      final d = _plus(i);
      if (reading(d).stars < 4) continue;
      final p = panchanga(d, pos);
      if (p.amavaka || badYogas.contains(p.yoga) || isVishti(p.karana) || p.goodTimes.isEmpty) continue;
      lines.add('${_date(d)}: ${_span(p.goodTimes.first)}');
    }
    if (lines.isEmpty) {
      return tr('ඉදිරි සති දෙකේ ඔයාට විශේෂයෙන්ම හොඳ දවසක් හමු වුණේ නැහැ. "හොඳ වෙලාවක් හොයන්න" කොටසෙන් වැඩි කාලයක් බලන්න.',
          'No specially good day in the next two weeks. Use "Find a good time" to look further.',
          'அடுத்த இரு வாரங்களில் சிறப்பான நல்ல நாள் இல்லை. "நல்ல நேரம் தேடுங்கள்" பகுதியில் மேலும் பாருங்கள்.');
    }
    return [
      tr('අලුත් වැඩක් පටන් ගන්න ඔයාට හොඳ දවස්:', 'Good days for you to start something new:', 'புதிய வேலை தொடங்க உங்களுக்கு நல்ல நாட்கள்:'),
      ...lines,
      tr('මඟුල්, ගෙවල් වගේ ලොකු වැඩ වලට "හොඳ වෙලාවක් හොයන්න" බලන්න.', 'For weddings, houses and other big events use "Find a good time".',
          'திருமணம், வீடு போன்ற பெரிய காரியங்களுக்கு "நல்ல நேரம் தேடுங்கள்" பாருங்கள்.'),
    ].join('\n');
  }
}
