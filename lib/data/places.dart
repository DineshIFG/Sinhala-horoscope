/// Sri Lankan towns with approximate coordinates (town centre, ±0.02°).
/// 1° of longitude = 4 minutes of time, so this is accurate enough for lagna.
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class Place {
  const Place(this.name, this.si, this.lat, this.lon,
      [this.timeZone = 'Asia/Colombo', this.country = 'LK']);
  final String name;
  final String si;
  final double lat;
  final double lon;
  final String timeZone;

  /// ISO country code, e.g. LK, AE, GB.
  final String country;

  String get label {
    if (si.isNotEmpty) return '$si ($name)';
    return country == 'LK' ? name : '$name ($country)';
  }

  bool matches(String q) {
    final lq = q.toLowerCase().trim();
    if (lq.isEmpty) return true;
    return name.toLowerCase().contains(lq) || si.contains(q.trim());
  }
}

List<Place>? _cache;

/// All places: Sri Lankan towns first, then cities abroad (largest first).
/// Loaded once from assets/data/places.json (GeoNames, CC BY 4.0).
Future<List<Place>> loadPlaces() async {
  if (_cache != null) return _cache!;
  try {
    final raw = await rootBundle.loadString('assets/data/places.json');
    final list = (jsonDecode(raw)['places'] as List).cast<Map<String, dynamic>>();
    _cache = [
      for (final m in list)
        Place(m['n'] as String, m['s'] as String, (m['la'] as num).toDouble(),
            (m['lo'] as num).toDouble(), m['tz'] as String, m['c'] as String),
    ];
  } catch (_) {
    _cache = sriLankaPlaces;
  }
  return _cache!;
}

const List<Place> sriLankaPlaces = [
  Place('Colombo', 'කොළඹ', 6.9271, 79.8612),
  Place('Sri Jayawardenepura Kotte', 'කෝට්ටේ', 6.8868, 79.9187),
  Place('Dehiwala-Mount Lavinia', 'දෙහිවල', 6.8390, 79.8650),
  Place('Moratuwa', 'මොරටුව', 6.7730, 79.8816),
  Place('Maharagama', 'මහරගම', 6.8480, 79.9265),
  Place('Homagama', 'හෝමාගම', 6.8441, 80.0029),
  Place('Kaduwela', 'කඩුවෙල', 6.9335, 79.9844),
  Place('Avissawella', 'අවිස්සාවේල්ල', 6.9553, 80.2040),
  Place('Gampaha', 'ගම්පහ', 7.0840, 80.0098),
  Place('Negombo', 'මීගමුව', 7.2008, 79.8737),
  Place('Kadawatha', 'කඩවත', 7.0016, 79.9530),
  Place('Kiribathgoda', 'කිරිබත්ගොඩ', 6.9800, 79.9290),
  Place('Wattala', 'වත්තල', 6.9897, 79.8917),
  Place('Kalutara', 'කළුතර', 6.5854, 79.9607),
  Place('Panadura', 'පානදුර', 6.7132, 79.9026),
  Place('Horana', 'හොරණ', 6.7159, 80.0626),
  Place('Kandy', 'මහනුවර', 7.2906, 80.6337),
  Place('Gampola', 'ගම්පොල', 7.1643, 80.5696),
  Place('Matale', 'මාතලේ', 7.4675, 80.6234),
  Place('Dambulla', 'දඹුල්ල', 7.8742, 80.6511),
  Place('Nuwara Eliya', 'නුවරඑළිය', 6.9497, 80.7891),
  Place('Hatton', 'හැටන්', 6.8916, 80.5955),
  Place('Galle', 'ගාල්ල', 6.0535, 80.2210),
  Place('Ambalangoda', 'අම්බලන්ගොඩ', 6.2355, 80.0538),
  Place('Matara', 'මාතර', 5.9549, 80.5550),
  Place('Hambantota', 'හම්බන්තොට', 6.1241, 81.1185),
  Place('Tangalle', 'තංගල්ල', 6.0243, 80.7941),
  Place('Embilipitiya', 'ඇඹිලිපිටිය', 6.3439, 80.8490),
  Place('Ratnapura', 'රත්නපුර', 6.6828, 80.3992),
  Place('Balangoda', 'බලන්ගොඩ', 6.6476, 80.7024),
  Place('Kegalle', 'කෑගල්ල', 7.2513, 80.3464),
  Place('Kurunegala', 'කුරුණෑගල', 7.4863, 80.3623),
  Place('Kuliyapitiya', 'කුලියාපිටිය', 7.4688, 80.0401),
  Place('Puttalam', 'පුත්තලම', 8.0362, 79.8283),
  Place('Chilaw', 'හලාවත', 7.5758, 79.7953),
  Place('Anuradhapura', 'අනුරාධපුරය', 8.3114, 80.4037),
  Place('Polonnaruwa', 'පොළොන්නරුව', 7.9403, 81.0188),
  Place('Badulla', 'බදුල්ල', 6.9934, 81.0550),
  Place('Bandarawela', 'බණ්ඩාරවෙල', 6.8259, 80.9982),
  Place('Monaragala', 'මොණරාගල', 6.8728, 81.3507),
  Place('Ampara', 'අම්පාර', 7.2975, 81.6820),
  Place('Batticaloa', 'මඩකලපුව', 7.7310, 81.6747),
  Place('Trincomalee', 'ත්‍රිකුණාමලය', 8.5874, 81.2152),
  Place('Vavuniya', 'වව්නියාව', 8.7514, 80.4971),
  Place('Mannar', 'මන්නාරම', 8.9810, 79.9044),
  Place('Mullaitivu', 'මුලතිව්', 9.2671, 80.8142),
  Place('Kilinochchi', 'කිලිනොච්චිය', 9.3803, 80.3770),
  Place('Jaffna', 'යාපනය', 9.6615, 80.0255),
];

/// Time zones offered when the birth place is outside Sri Lanka.
const List<String> otherTimeZones = [
  'Asia/Colombo',
  'Asia/Kolkata',
  'Asia/Dubai',
  'Asia/Qatar',
  'Asia/Riyadh',
  'Asia/Kuwait',
  'Asia/Singapore',
  'Asia/Tokyo',
  'Asia/Seoul',
  'Europe/London',
  'Europe/Rome',
  'Europe/Paris',
  'America/Toronto',
  'America/New_York',
  'Australia/Sydney',
  'Australia/Melbourne',
  'Pacific/Auckland',
];
