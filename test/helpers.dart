import 'package:hadahana/engine/constants.dart';
import 'package:hadahana/engine/dasha.dart';
import 'package:hadahana/engine/horoscope.dart';

/// Words a reader who doesn't know astrology would not understand.
const jargon = [
  'වන ගෙය',
  'ගෙයි',
  'ගෙවල්',
  'අධිපති',
  'කාරක',
  'දෘෂ්ටි',
  'උච්ච',
  'ස්වක්ෂේත්‍ර',
  'කේන්ද්‍ර',
  'ත්‍රිකෝණ',
  'දුෂ්ථාන',
  'නවාංශ',
  'වර්ගෝත්තම',
  'අස්ත',
  'ගෝචර',
  'සප්තම',
  'පාප',
  'පීඩිත',
  'වක්‍ර',
];

/// Builds a synthetic chart: lagna in [lagnaRashi] (null = time unknown),
/// grahas spread around the zodiac so every bhava and strength case is hit.
Horoscope chart(
  int? lagnaRashi, {
  double shift = 0,
  Map<Graha, double>? at,
  bool? female,
  DateTime? born,
}) {
  final birth = born ?? DateTime.utc(1990, 5, 15, 5);
  final longs = <Graha, double>{
    for (final g in Graha.values) g: at?[g] ?? (g.index * 41.0 + shift) % 360,
  };
  final lagnaLon = lagnaRashi == null ? null : lagnaRashi * 30.0 + 10;
  final first = lagnaRashi ?? rashiOf(longs[Graha.chandra]!);
  return Horoscope(
    input: BirthInput(
      female: female,
      name: 'test',
      year: birth.year,
      month: birth.month,
      day: birth.day,
      hour: 10,
      minute: 30,
      lat: 6.93,
      lon: 79.85,
      placeName: 'Colombo',
    ),
    birthUtc: birth,
    julianDay: 0,
    ayanamsa: 0,
    lagnaLongitude: lagnaLon,
    grahas: [
      for (final g in Graha.values)
        GrahaPosition(
          graha: g,
          longitude: longs[g]!,
          speed: g == Graha.shani ? -0.01 : 1,
          bhava: (rashiOf(longs[g]!) - first + 12) % 12 + 1,
        ),
    ],
    dasha: vimshottari(longs[Graha.chandra]!, birth),
  );
}
