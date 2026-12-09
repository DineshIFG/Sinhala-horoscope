# Hadahana (හඳහන)

Sri Lankan style horoscope app built with Flutter. Enter birth date, time and
place; the app calculates:

- Lagnaya and the kendaraya (whole-sign houses)
- Positions of the 9 graha (Ravi ... Ketu), with nakath, pada, uchcha / neecha / vakri
- Janma nakatha and pada
- Vimshottari maha dasha and antara dasha (120 years), with the current one highlighted
- Sinhala palapala: lagna, nakath, current dasha / antara, gochara (Shani, Guru), graha in bhava

All calculation runs on the phone, offline.

## New in v2

- Saved profiles on the phone (SharedPreferences, JSON), with backup / restore
- Porondam: the 10 main porondam (nakath, gana, mahendra, stree deergha, yoni,
  rashi, rashyadhipathi, vashya, rajju, vedha) + varna, nadi, gothra, dina and
  papa comparison (`lib/engine/porondam.dart`). Tables still need checking by
  an astrologer; vruksha, ayush, pakshi, bhootha and linga are not in yet.
- Place search: 90 Sri Lankan towns + about 1,200 cities abroad with their
  time zone (`assets/data/places.json`, from GeoNames, CC BY 4.0, and madurapa/sri-lanka-provinces-districts-cities, MIT)
- New Material 3 UI: home (profiles), porondam, settings
- AdMob banner + interstitial (max 3 a day) with Google TEST ids
  (`lib/ads/ad_service.dart`, `AndroidManifest.xml`). Replace with your own
  ids only for the release build.
- targetSdk 36 (Play Store requirement from 2026-08-31)

## How the calculation works

| Step | Code |
| --- | --- |
| Local birth time to UTC with historical Sri Lanka time zones (UTC+6:30 / +6:00 in 1996-2006) | `lib/engine/horoscope.dart` (`BirthInput.toUtc`) |
| Planet positions, Lahiri ayanamsa, lagnaya (Swiss Ephemeris, Moshier mode, no data files) | `lib/engine/ephemeris.dart` |
| Rashi, nakath, pada, uchcha tables | `lib/engine/constants.dart` |
| Vimshottari dasha | `lib/engine/dasha.dart` |
| Palapala rules | `lib/palapala/palapala.dart` |
| Palapala Sinhala text (draft) | `lib/palapala/texts_si.dart` |
| Porondam rules and papa | `lib/engine/porondam.dart` |
| Places (search list) | `assets/data/places.json`, `lib/data/places.dart` |
| Saved profiles | `lib/data/profile.dart`, `lib/data/profile_store.dart` |
| Ads | `lib/ads/ad_service.dart` |

## Run

```bash
flutter pub get
flutter run            # Android / iOS device or emulator
flutter run -d chrome  # web
```

On web you can open a chart directly from the URL:
`?name=Nimal&d=1990-05-15&t=10:30&p=Colombo` (`t=x` = birth time unknown).

## iPhone (iOS)

The iOS project is ready (bundle id `lk.lagnachat.app`, iPhone only, iOS 15+,
Swift Package Manager, AdMob TEST ids for iOS, notification / ATT / photo strings in
`ios/Runner/Info.plist`). Building needs a Mac or Codemagic (`codemagic.yaml`).
Steps, App Store privacy answers and the release checklist: `docs/ios/IOS_BUILD.md`.
App Store text: `docs/ios/APP_STORE_LISTING.md`. Optional home screen widget:
`docs/ios/TodayWidget.swift`.

## Tests

```bash
flutter test test/dasha_test.dart     # pure Dart: nakath, dasha, time zones
```

`test/engine_test.dart` checks planet and lagna positions against independent
reference values. It needs the native Swiss Ephemeris library:

```bash
# build it once from the sweph package sources (Linux/macOS)
cd ~/.pub-cache/hosted/pub.dev/sweph-*/native
gcc -O2 -shared -fPIC -DDART_SHARED_LIB -Isweph/src sweph/src/{swecl,swedate,swehel,swehouse,swejpl,swemmoon,swemplan,sweph,swephlib}.c -lm -o /tmp/libsweph.so
cd -
SWEPH_DYLIB_PATH=/tmp/libsweph.so flutter test
```

## Still to confirm (marked as guesses)

- Lahiri ayanamsa, mean node for Rahu, and 365.25-day dasha years match local astrologers
- Direction of houses in the Sinhala kendaraya (`clockwise` flag in `lib/ui/chart_painter.dart`)
- Palapala text is a first draft; it should be reviewed by a jyothishya weda mahattaya

## License

Uses [sweph](https://pub.dev/packages/sweph) (Swiss Ephemeris), which is
AGPL-3.0. This app is therefore distributed under AGPL-3.0 and its source must
stay public.
