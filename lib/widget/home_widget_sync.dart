/// Home screen widget ("අද"): the app writes the next 7 days into the
/// widget's storage, one set of keys per date, so the widget shows the
/// right day even if the app is not opened for a few days. The Android
/// side is android/app/src/main/kotlin/lk/lagnachat/app/TodayWidget.kt;
/// the iPhone side is a WidgetKit extension (docs/ios/TodayWidget.swift,
/// added in Xcode, see docs/ios/IOS_BUILD.md). Both read the same keys.
library;

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../engine/constants.dart';
import '../engine/horoscope.dart';
import '../engine/panchanga.dart';
import '../i18n/lang.dart';
import '../palapala/daily.dart';

class WidgetDay {
  const WidgetDay({required this.date, required this.head, required this.title, required this.rahu, required this.tip});

  /// yyyy-MM-dd, the key the widget looks up.
  final String date;

  /// "අද · දෙසැම්බර් 9 · බදාදා".
  final String head;

  /// "දිනේෂ් ★★★★☆", or the nakath when there is no chart.
  final String title;
  final String rahu;
  final String tip;
}

String _two(int n) => n.toString().padLeft(2, '0');
String widgetKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// The widget's text for [days] days from [now] (local date).
List<WidgetDay> widgetDays({
  required DateTime now,
  required PositionsAt pos,
  Horoscope? h,
  LithaPlace place = const LithaPlace(),
  int days = 7,
}) {
  final out = <WidgetDay>[];
  for (var i = 0; i < days; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    final p = panchanga(day, pos, place: place);
    final noon = pos(DateTime.utc(day.year, day.month, day.day, 6, 30));
    final moon = noon[Graha.chandra]!;
    final good = p.goodTimes.isEmpty ? null : p.goodTimes.first;
    String title;
    if (h != null) {
      final r = dailyPersonal(h, rashiOf(moon), nakathOf(moon), day: day);
      final name = h.input.name.isEmpty ? tr('ඔයා', 'You', 'நீங்கள்') : h.input.name;
      title = '$name  ${'★' * r.stars}${'☆' * (5 - r.stars)}';
    } else {
      title = tr('${nakathL[nakathOf(moon)]} නැකත', 'Star: ${nakathL[nakathOf(moon)]}', 'நட்சத்திரம்: ${nakathL[nakathOf(moon)]}');
    }
    out.add(WidgetDay(
      date: widgetKey(day),
      head: '${tr('අද', 'Today', 'இன்று')} · ${monthL[day.month - 1]} ${day.day} · ${weekdayL[day.weekday]}',
      title: p.poya != null ? '${p.poya} · $title' : title,
      rahu: '${tr('රාහු කාලය', 'Rahu kalam', 'ராகு காலம்')} ${hm(place, p.rahuKalaya.start)}-${hm(place, p.rahuKalaya.end)}',
      tip: good == null ? '' : '${tr('සුබ වෙලාව', 'Good time', 'நல்ல நேரம்')} ${hm(place, good.start)}-${hm(place, good.end)}',
    ));
  }
  return out;
}

/// Android can add the widget from inside the app (most launchers).
Future<bool> canAddHomeWidget() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    if (!(await HomeWidget.isRequestPinWidgetSupported() ?? false)) return false;
    return (await HomeWidget.getInstalledWidgets()).isEmpty;
  } catch (e) {
    debugPrint('pin widget: $e');
    return false;
  }
}

Future<void> addHomeWidget() async {
  try {
    await HomeWidget.requestPinWidget(qualifiedAndroidName: _androidWidget);
  } catch (e) {
    debugPrint('pin widget: $e');
  }
}

const _androidWidget = 'lk.lagnachat.app.TodayWidget';

/// iPhone: the widget extension's `kind` and the App Group both the app and
/// the widget belong to (set in Xcode > Signing & Capabilities).
const iosWidgetKind = 'TodayWidget';
const iosAppGroup = 'group.lk.lagnachat.app';

/// Writes the days and asks Android / iOS to redraw the widget. Does
/// nothing elsewhere. On an iPhone without the widget extension the writes
/// fail quietly.
Future<void> syncHomeWidget(List<WidgetDay> days) async {
  if (kIsWeb) return;
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  if (!ios && defaultTargetPlatform != TargetPlatform.android) return;
  try {
    if (ios) await HomeWidget.setAppGroupId(iosAppGroup);
    for (final d in days) {
      await HomeWidget.saveWidgetData<String>('${d.date}_head', d.head);
      await HomeWidget.saveWidgetData<String>('${d.date}_title', d.title);
      await HomeWidget.saveWidgetData<String>('${d.date}_rahu', d.rahu);
      await HomeWidget.saveWidgetData<String>('${d.date}_tip', d.tip);
    }
    await HomeWidget.updateWidget(qualifiedAndroidName: _androidWidget, iOSName: iosWidgetKind);
  } catch (e) {
    debugPrint('home widget: $e');
  }
}
