/// What to notify and when (pure Dart, so it can be tested): the morning
/// palapala for the next days, the day before a poya, and the day before
/// Shani / Guru / Rahu change rashi.
library;

import '../data/avurudu.dart';
import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../palapala/daily.dart';
import '../palapala/lucky.dart';
import '../palapala/remedies.dart';
import '../i18n/lang.dart';
import '../palapala/year_ahead.dart';
import 'notify_open.dart';

class PlannedNotification {
  const PlannedNotification({required this.id, required this.at, required this.title, required this.body, this.payload});
  final int id;

  /// What a tap opens (see [NotifyTarget]).
  final String? payload;

  /// Local wall-clock time (in the litha place's time zone).
  final DateTime at;
  final String title;
  final String body;
}

String _stars(int n) => '★' * n + '☆' * (5 - n);

/// One family member whose palapala goes out each morning.
class NotifyPerson {
  const NotifyPerson(this.h, {this.label, this.id});

  /// Id of the saved profile, so a tap can open it.
  final String? id;
  final Horoscope h;

  /// "අම්මා", "මම" ... (null: just the name).
  final String? label;

  String get title {
    final name = h.input.name;
    if (label == null) return name.isEmpty ? tr('ඔයාගේ', 'Your', 'உங்கள்') : tr('$name ගේ', '$name\'s', '$name -');
    return name.isEmpty ? tr('$label ගේ', '$label\'s', '$label -') : tr('$label ($name) ගේ', '$label ($name):', '$label ($name) -');
  }
}

/// [now] is local wall-clock time. [people]: the family members to send
/// the morning palapala for (the first also gets the graha maaru alerts).
/// [h] is a shortcut for one person.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required PositionsAt pos,
  Horoscope? h,
  List<NotifyPerson> people = const [],
  LithaPlace place = const LithaPlace(),
  int dailyHour = 7,
  int days = 7,
  bool daily = true,
  bool events = true,
  bool rahuAlert = false,
  int rahuBefore = 15,
  bool birthdays = true,
  bool evening = false,
  bool comeBack = false,
}) {
  final out = <PlannedNotification>[];
  final today = DateTime(now.year, now.month, now.day);
  if (people.isEmpty && h != null) people = [NotifyPerson(h)];
  h = people.isEmpty ? null : people.first.h;

  if (daily) {
    for (var i = 0; i < days; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      final at = DateTime(day.year, day.month, day.day, dailyHour);
      if (!at.isAfter(now)) continue;
      final p = panchanga(day, pos, place: place);
      final noon = pos(DateTime.utc(day.year, day.month, day.day, 6, 30));
      final mr = rashiOf(noon[Graha.chandra]!);
      final rahu = '${hm(place, p.rahuKalaya.start)}-${hm(place, p.rahuKalaya.end)}';
      final lithaLine = tr('${tithiName(p.tithi)}, ${nakathSi[p.nakath]} නැකත. රාහු කාලය $rahu.',
          'Star: ${nakathL[p.nakath]}. Rahu kalam $rahu.', 'நட்சத்திரம்: ${nakathL[p.nakath]}. ராகு காலம் $rahu.');
      if (people.isNotEmpty) {
        final nak = nakathOf(noon[Graha.chandra]!);
        final lucky = LuckyDay(day, pos);
        final dayGraha = weekdayGraha[day.weekday]!;
        for (var k = 0; k < people.length; k++) {
          final r = dailyPersonal(people[k].h, mr, nak, day: day, lucky: lucky);
          final body = StringBuffer(r.text);
          if (r.taraText != null) body.write('\n${r.taraText}');
          body.write(tr('\nසුබ වර්ණය: ${r.colour} · සුබ අංකය: ${r.number}', '\nLucky colour: ${r.colour} · number: ${r.number}',
              '\nஅதிர்ஷ்ட நிறம்: ${r.colour} · எண்: ${r.number}'));
          if (r.stars <= 2) body.write('\n${tr('පිළියම', 'Remedy', 'பரிகாரம்')}: ${grahaRemedy(dayGraha).short}');
          if (k == 0) body.write('\n$lithaLine');
          out.add(PlannedNotification(
            id: 100 + k * 10 + i,
            at: at.add(Duration(minutes: k)),
            title: '${people[k].title} ${tr('අද', 'day', 'இன்று')}  ${_stars(r.stars)}',
            body: body.toString(),
            payload: NotifyTarget.todayOf(people[k].id),
          ));
        }
      } else {
        out.add(PlannedNotification(id: 100 + i, at: at, title: tr('අද ලිත', 'Today\'s almanac', 'இன்றைய பஞ்சாங்கம்'), body: lithaLine, payload: NotifyTarget.today));
      }
    }
  }

  // "How is tomorrow?" each evening, for the first person.
  if (evening && h != null) {
    for (var i = 0; i < days; i++) {
      final at = DateTime(today.year, today.month, today.day + i, eveningHour, eveningMinute);
      if (!at.isAfter(now)) continue;
      final day = DateTime(today.year, today.month, today.day + i + 1);
      final r = _readingOn(h, day, pos);
      out.add(PlannedNotification(
        id: 700 + i,
        at: at,
        title: '${tr('හෙට දවස ඔයාට', 'Your day tomorrow', 'நாளை உங்களுக்கு')}  ${_stars(r.stars)}',
        body: '${r.text}\n${tr('අද දවස ගියේ කොහොමද? App එකේ ලකුණු කරන්න.', 'How did today go? Mark it in the app.', 'இன்றைய நாள் எப்படிப் போனது? App-இல் குறியுங்கள்.')}',
        payload: NotifyTarget.tomorrow,
      ));
    }
  }

  // Only two gentle reminders for someone who stops opening the app: every
  // opening plans again, so these go out only after 10 and 21 quiet days.
  if (comeBack) {
    for (final (k, after) in comeBackDays.indexed) {
      final day = DateTime(today.year, today.month, today.day + after);
      final r = h == null ? null : _readingOn(h, day, pos);
      out.add(PlannedNotification(
        id: 800 + k,
        at: DateTime(day.year, day.month, day.day, dailyHour, 30),
        title: r == null
            ? tr('අද දවස ගැන බලමුද?', 'Shall we look at today?', 'இன்றைய நாளைப் பார்ப்போமா?')
            : '${tr('අද දවස ඔයාට', 'Your day today', 'இன்று உங்களுக்கு')}  ${_stars(r.stars)}',
        body: r?.text ?? tr('අද නැකත, රාහු කාලය සහ හැම ලග්නයකම පලාපල බලන්න.', 'See today\'s star, Rahu kalam and every lagna.', 'இன்றைய நட்சத்திரம், ராகு காலம், எல்லா லக்ன பலன்களையும் பாருங்கள்.'),
        payload: NotifyTarget.today,
      ));
    }
  }

  if (rahuAlert) {
    for (var i = 0; i < days; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      final r = panchanga(day, pos, place: place).rahuKalaya;
      final at = localTime(place, r.start).subtract(Duration(minutes: rahuBefore));
      if (!at.isAfter(now)) continue;
      final span = '${hm(place, r.start)}-${hm(place, r.end)}';
      out.add(PlannedNotification(
        id: 400 + i,
        at: at,
        title: tr('තව විනාඩි $rahuBefore කින් රාහු කාලය', 'Rahu kalam in $rahuBefore minutes', 'இன்னும் $rahuBefore நிமிடத்தில் ராகு காலம்'),
        body: tr('රාහු කාලය $span. අලුත් වැඩක්, ගමනක් හෝ ගනුදෙනුවක් පටන් ගන්න එක මේ වෙලාවෙන් පස්සට දාන්න.',
            'Rahu kalam $span. Put off starting new work, a journey or a deal until it ends.',
            'ராகு காலம் $span. புதிய வேலை, பயணம் அல்லது கொடுக்கல்-வாங்கலை இது முடிந்த பின் தொடங்குங்கள்.'),
        payload: NotifyTarget.today,
      ));
    }
  }

  if (birthdays) {
    for (var k = 0; k < people.length; k++) {
      final b = people[k].h.input;
      var day = DateTime(today.year, b.month, b.day);
      if (day.isBefore(today)) day = DateTime(today.year + 1, b.month, b.day);
      if (day.difference(today).inDays > 31) continue;
      final at = DateTime(day.year, day.month, day.day, 8, 30);
      if (!at.isAfter(now)) continue;
      final age = day.year - b.year;
      out.add(PlannedNotification(
        id: 500 + k,
        at: at,
        title: tr('අද ${people[k].title} උපන්දිනය 🎂', '${people[k].title} birthday today 🎂', 'இன்று ${people[k].title} பிறந்தநாள் 🎂'),
        body: tr('සුබ උපන්දිනයක්! වයස $age යි. ලබන අවුරුද්ද කොහොමද කියලා app එකේ "ලබන අවුරුද්ද" කොටසේ බලන්න.',
            'Happy birthday! Turning $age. See how the coming year looks in the "Year ahead" part of the app.',
            'பிறந்தநாள் வாழ்த்துகள்! வயது $age. வரும் ஆண்டு எப்படி என்று app-இல் "வரும் ஆண்டு" பகுதியில் பாருங்கள்.'),
        payload: NotifyTarget.yearOf(people[k].id),
      ));
    }
  }

  if (events && place.timeZone == 'Asia/Colombo') {
    var k = 0;
    for (final y in avuruduYears) {
      for (final i in y.items) {
        if (i.at == null) continue;
        final at = i.at!.subtract(const Duration(minutes: 30));
        if (!at.isAfter(now) || at.difference(now).inDays > 60) continue;
        out.add(PlannedNotification(
          id: 600 + k++,
          at: at,
          title: tr('තව විනාඩි 30 කින්: ${i.title}', 'In 30 minutes: ${i.title}', '30 நிமிடத்தில்: ${i.title}'),
          body: [
            '${i.at!.hour.toString().padLeft(2, '0')}:${i.at!.minute.toString().padLeft(2, '0')}',
            if (i.colour != null) tr('වර්ණය: ${i.colour}', 'Colour: ${i.colour}', 'நிறம்: ${i.colour}'),
            if (i.direction != null) tr('දිශාව: ${i.direction}', 'Face: ${i.direction}', 'திசை: ${i.direction}'),
            if (i.steps != null) i.steps!,
          ].join(' · '),
          payload: NotifyTarget.avurudu,
        ));
      }
    }
  }

  if (events) {
    var n = 0;
    for (final (day, name) in poyaDays(today, 45, pos, place: place)) {
      final at = DateTime(day.year, day.month, day.day - 1, 18);
      if (!at.isAfter(now)) continue;
      out.add(PlannedNotification(id: 300 + n++, at: at, title: tr('හෙට $name', 'Tomorrow: $name', 'நாளை: $name'),
          body: tr('හෙට $name දිනයයි.', 'Tomorrow is $name.', 'நாளை $name.'), payload: NotifyTarget.tomorrow));
    }
    if (h != null) {
      final y = yearAhead(h, DateTime.utc(today.year, today.month, today.day), pos);
      var k = 0;
      for (final c in y.changes) {
        final local = localTime(place, c.date);
        final at = DateTime(local.year, local.month, local.day - 1, 8);
        if (!at.isAfter(now) || at.difference(now).inDays > 60) continue;
        out.add(PlannedNotification(id: 200 + k++, at: at, title: tr('ග්‍රහ මාරුවක්: ${c.graha.si}', 'Planet change: ${c.graha.loc}', 'கிரகப் பெயர்ச்சி: ${c.graha.loc}'),
            body: tr(c.si, '${c.graha.loc} moves into ${rashiL[c.toRashi]} (house ${c.house} from your Moon sign) - ${c.good ? 'good for you' : 'take care'}.',
                '${c.graha.loc} ${rashiL[c.toRashi]} ராசிக்குப் பெயர்கிறது (உங்கள் ராசியிலிருந்து ${c.house}) - ${c.good ? 'நன்மை' : 'கவனம் தேவை'}.'), payload: NotifyTarget.yearOf(people.first.id)));
      }
    }
  }
  return out;
}

const int eveningHour = 19, eveningMinute = 30;

/// Days without opening the app after which a reminder goes out.
const List<int> comeBackDays = [10, 21];

DailyReading _readingOn(Horoscope h, DateTime day, PositionsAt pos) {
  final moon = pos(DateTime.utc(day.year, day.month, day.day, 6, 30))[Graha.chandra]!;
  return dailyPersonal(h, rashiOf(moon), nakathOf(moon), day: day);
}

/// iOS drops pending notifications past 64; leave a little room.
const int iosPendingLimit = 60;

/// The [max] soonest notifications of [plan], in time order.
List<PlannedNotification> soonestFirst(List<PlannedNotification> plan, int max) {
  final sorted = [...plan]..sort((a, b) => a.at.compareTo(b.at));
  return sorted.length <= max ? sorted : sorted.sublist(0, max);
}
