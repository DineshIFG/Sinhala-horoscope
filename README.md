# Hadahana (හඳහන)

Sri Lankan style horoscope app built with Flutter. Enter birth date, time and
place; the app calculates:

- Lagnaya and the kendaraya (whole-sign houses)
- Positions of the 9 graha (Ravi ... Ketu), with nakath, pada, uchcha / neecha / vakri
- Janma nakatha and pada
- Vimshottari maha dasha and antara dasha (120 years), with the current one highlighted
- Sinhala palapala: lagna, nakath, current dasha / antara, gochara (Shani, Guru), graha in bhava

All calculation runs on the phone, offline.

## How the calculation works

| Step | Code |
| --- | --- |
| Local birth time to UTC with historical Sri Lanka time zones (UTC+6:30 / +6:00 in 1996-2006) | `lib/engine/horoscope.dart` (`BirthInput.toUtc`) |
| Planet positions, Lahiri ayanamsa, lagnaya (Swiss Ephemeris, Moshier mode, no data files) | `lib/engine/ephemeris.dart` |
| Rashi, nakath, pada, uchcha tables | `lib/engine/constants.dart` |
| Vimshottari dasha | `lib/engine/dasha.dart` |
| Palapala rules | `lib/palapala/palapala.dart` |
| Palapala Sinhala text (draft) | `lib/palapala/texts_si.dart` |
| Town coordinates | `lib/data/places.dart` |

## Run

```bash
flutter pub get
flutter run            # Android / iOS device or emulator
flutter run -d chrome  # web
```

On web you can open a chart directly from the URL:
`?name=Nimal&d=1990-05-15&t=10:30&p=Colombo` (`t=x` = birth time unknown).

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
