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
  // Main towns added 2026-12 (dinesh's list; coordinates from madurapa/sri-lanka-provinces-districts-cities, MIT, checked by hand).
  Place('Nugegoda', 'නුගේගොඩ', 6.8649, 79.8997),
  Place('Piliyandala', 'පිළියන්දල', 6.8018, 79.9227),
  Place('Borella', 'බොරැල්ල', 6.9147, 79.8778),
  Place('Wellawatte', 'වැල්ලවත්ත', 6.8741, 79.8606),
  Place('Rajagiriya', 'රාජගිරිය', 6.9094, 79.8943),
  Place('Ragama', 'රාගම', 7.0232, 79.9078),
  Place('Veyangoda', 'වෙයන්ගොඩ', 7.1662, 80.0559),
  Place('Nittambuwa', 'නිට්ටඹුව', 7.1424, 80.1038),
  Place('Divulapitiya', 'දිවුලපිටිය', 7.2303, 80.0165),
  Place('Mirigama', 'මීරිගම', 7.2271, 80.1568),
  Place('Seeduwa', 'සීදුව', 7.1407, 79.8870),
  Place('Aluthgama', 'අළුත්ගම', 6.4344, 80.0003),
  Place('Matugama', 'මතුගම', 6.5219, 80.1137),
  Place('Wadduwa', 'වාද්දුව', 6.6363, 79.9528),
  Place('Bandaragama', 'බණ්ඩාරගම', 6.7144, 79.9891),
  Place('Payagala', 'පයාගල', 6.5186, 79.9948),
  Place('Ingiriya', 'ඉංගිරිය', 6.7404, 80.1625),
  Place('Peradeniya', 'පේරාදෙණිය', 7.2699, 80.5938),
  Place('Nawalapitiya', 'නාවලපිටිය', 7.0447, 80.5161),
  Place('Katugastota', 'කටුගස්තොට', 7.3360, 80.6214),
  Place('Kundasale', 'කුණ්ඩසාලේ', 7.2822, 80.6943),
  Place('Digana', 'දිගන', 7.2900, 80.7600),
  Place('Teldeniya', 'තෙල්දෙණිය', 7.3154, 80.7449),
  Place('Galagedara', 'ගලගෙදර', 7.3700, 80.5327),
  Place('Galewela', 'ගලේවෙල', 7.7565, 80.5772),
  Place('Naula', 'නාඋල', 7.7071, 80.6521),
  Place('Ukuwela', 'උකුවෙල', 7.4235, 80.6306),
  Place('Rattota', 'රත්තොට', 7.5173, 80.6715),
  Place('Pallepola', 'පල්ලේපොල', 7.6230, 80.6049),
  Place('Yatawatta', 'යටවත්ත', 7.5635, 80.5877),
  Place('Ginigathena', 'ගිනිගතැන', 6.9893, 80.4927),
  Place('Kotagala', 'කොටගල', 6.9297, 80.6049),
  Place('Nanu Oya', 'නානුඔය', 6.9403, 80.7408),
  Place('Ragala', 'රාගල', 6.9950, 80.7850),
  Place('Lindula', 'ලිඳුල', 6.9019, 80.6717),
  Place('Hanguranketha', 'හඟුරන්කෙත', 7.1590, 80.7790),
  Place('Elpitiya', 'ඇල්පිටිය', 6.2880, 80.1596),
  Place('Baddegama', 'බද්දේගම', 6.1688, 80.1794),
  Place('Karapitiya', 'කරාපිටිය', 6.0627, 80.2263),
  Place('Balapitiya', 'බලපිටිය', 6.2784, 80.0403),
  Place('Ahangama', 'අහංගම', 5.9740, 80.3622),
  Place('Akuressa', 'අකුරැස්ස', 6.1001, 80.4760),
  Place('Dikwella', 'දික්වැල්ල', 5.9717, 80.6951),
  Place('Hakmana', 'හක්මන', 6.0790, 80.6510),
  Place('Kamburupitiya', 'කඹුරුපිටිය', 6.0779, 80.5633),
  Place('Deniyaya', 'දෙණියාය', 6.3425, 80.5597),
  Place('Tissamaharama', 'තිස්සමහාරාම', 6.2792, 81.2877),
  Place('Beliatta', 'බෙලිඅත්ත', 6.0482, 80.7339),
  Place('Ambalantota', 'අම්බලන්තොට', 6.1226, 81.0238),
  Place('Walasmulla', 'වළස්මුල්ල', 6.1509, 80.6937),
  Place('Middeniya', 'මිද්දෙණිය', 6.2514, 80.7642),
  Place('Suriyawewa', 'සූරියවැව', 6.3200, 81.0000),
  Place('Kirinda', 'කිරින්ද', 6.2352, 81.3344),
  Place('Nallur', 'නල්ලූර්', 9.6702, 80.0395),
  Place('Chavakachcheri', 'චාවකච්චේරි', 9.6665, 80.1321),
  Place('Kopay', 'කෝපායි', 9.7043, 80.0786),
  Place('Manipay', 'මනිපායි', 9.7291, 79.9925),
  Place('Tellippalai', 'තෙල්ලිප්පල්ලයි', 9.7911, 80.0339),
  Place('Karainagar', 'කරෙයිනගර්', 9.7481, 79.8829),
  Place('Pesalai', 'පේසාලෙයි', 9.0828, 79.8101),
  Place('Talaimannar', 'තලෙයිමන්නාරම', 9.0834, 79.7344),
  Place('Murunkan', 'මුරුන්කන්', 8.8328, 80.0339),
  Place('Madhu', 'මඩු', 8.8540, 80.2030),
  Place('Omanthai', 'ඕමන්තයි', 8.8724, 80.5077),
  Place('Nedunkeni', 'නෙඩුන්කේනි', 9.0537, 80.6604),
  Place('Cheddikulam', 'චෙඩ්ඩිකුලම්', 8.6656, 80.2962),
  Place('Puthukkudiyiruppu', 'පුදුක්කුඩිඉරිප්පු', 9.3158, 80.6926),
  Place('Oddusuddan', 'ඔඩ්ඩුසුඩාන්', 9.1539, 80.6497),
  Place('Mankulam', 'මාන්කුලම්', 9.1370, 80.4452),
  Place('Paranthan', 'පරන්තන්', 9.4414, 80.4048),
  Place('Poonakary', 'පූනකරි', 9.5033, 80.2112),
  Place('Akkarayankulam', 'අක්කරායන්කුලම්', 9.3261, 80.3018),
  Place('Pallai', 'පලෙයි', 9.6015, 80.3289),
  Place('Kattankudy', 'කාත්තන්කුඩි', 7.6854, 81.7260),
  Place('Valaichchenai', 'වාලච්චේන', 7.9213, 81.5247),
  Place('Kaluwanchikudy', 'කළුවංචිකුඩි', 7.5294, 81.7946),
  Place('Oddamavadi', 'ඔට්ටමාවඩි', 7.9031, 81.5240),
  Place('Chenkalady', 'චෙන්කලඩි', 7.7859, 81.5898),
  Place('Akkaraipattu', 'අක්කරපත්තුව', 7.2184, 81.8541),
  Place('Sammanthurai', 'සම්මාන්තුරේ', 7.3575, 81.7951),
  Place('Pottuvil', 'පොතුවිල්', 6.8753, 81.8306),
  Place('Nintavur', 'නින්දවූර්', 7.3212, 81.8579),
  Place('Sainthamaruthu', 'සායින්දමරුදු', 7.3930, 81.8361),
  Place('Uhana', 'උහන', 7.3630, 81.6353),
  Place('Maha Oya', 'මහඔය', 7.5312, 81.3561),
  Place('Kinniya', 'කින්නියා', 8.5025, 81.1804),
  Place('Muttur', 'මූතූර්', 8.4579, 81.2684),
  Place('Kantale', 'කන්තලේ', 8.3513, 81.0070),
  Place('Nilaveli', 'නිලාවැලි', 8.6927, 81.1885),
  Place('Thambalagamuwa', 'තඹලගමුව', 8.5000, 81.0900),
  Place('China Bay', 'චීන වරාය', 8.5629, 81.1990),
  Place('Narammala', 'නාරම්මල', 7.4325, 80.2154),
  Place('Pannala', 'පන්නල', 7.3300, 80.0200),
  Place('Wariyapola', 'වාරියපොළ', 7.6239, 80.2433),
  Place('Nikaweratiya', 'නිකවැරටිය', 7.7554, 80.1191),
  Place('Mawathagama', 'මාවතගම', 7.4369, 80.4538),
  Place('Polgahawela', 'පොල්ගහවෙල', 7.3275, 80.2935),
  Place('Bingiriya', 'බින්ගිරිය', 7.5982, 79.9372),
  Place('Alawwa', 'අලව්ව', 7.2954, 80.2366),
  Place('Wennappuwa', 'වෙන්නප්පුව', 7.3493, 79.8353),
  Place('Marawila', 'මාරවිල', 7.4239, 79.8353),
  Place('Nattandiya', 'නාත්තණ්ඩිය', 7.4125, 79.8591),
  Place('Dankotuwa', 'දංකොටුව', 7.2975, 79.8822),
  Place('Madampe', 'මාදම්පේ', 7.4972, 79.8413),
  Place('Anamaduwa', 'ආනමඩුව', 7.8778, 80.0111),
  Place('Kalpitiya', 'කල්පිටිය', 8.2300, 79.7600),
  Place('Norochcholai', 'නොරච්චෝලේ', 8.0132, 79.7242),
  Place('Kekirawa', 'කැකිරාව', 8.0421, 80.5938),
  Place('Eppawala', 'එප්පාවල', 8.1441, 80.4119),
  Place('Medawachchiya', 'මැදවච්චිය', 8.5375, 80.4910),
  Place('Thambuttegama', 'තඹුත්තේගම', 8.1540, 80.3046),
  Place('Galenbindunuwewa', 'ගලෙන්බිඳුනුවැව', 8.2921, 80.7173),
  Place('Nochchiyagama', 'නොච්චියාගම', 8.2926, 80.2266),
  Place('Horowpothana', 'හොරොව්පතාන', 8.5570, 80.8313),
  Place('Kaduruwela', 'කදුරුවෙල', 7.9330, 81.0300),
  Place('Hingurakgoda', 'හිඟුරක්ගොඩ', 8.0416, 80.9532),
  Place('Medirigiriya', 'මැදිරිගිරිය', 8.1396, 80.9678),
  Place('Welikanda', 'වැලිකන්ද', 7.9460, 81.2491),
  Place('Aralaganwila', 'අරලගන්විල', 7.7828, 81.1845),
  Place('Bakamuna', 'බකමූණ', 7.7806, 80.8184),
  Place('Welimada', 'වැලිමඩ', 6.9019, 80.9079),
  Place('Mahiyanganaya', 'මහියංගනය', 7.3316, 81.0037),
  Place('Passara', 'පස්සර', 6.9349, 81.1527),
  Place('Hali-Ela', 'හාලි ඇල', 6.9555, 81.0314),
  Place('Diyatalawa', 'දියතලාව', 6.8070, 80.9572),
  Place('Lunugala', 'ලුණුගල', 7.0404, 81.2017),
  Place('Bibile', 'බිබිලේ', 7.1650, 81.2230),
  Place('Buttala', 'බුත්තල', 6.7589, 81.2491),
  Place('Siyambalanduwa', 'සියඹලාණ්ඩුව', 6.9065, 81.5610),
  Place('Badalkumbura', 'බඩල්කුඹුර', 6.8956, 81.2364),
  Place('Thanamalwila', 'තණමල්විල', 6.4398, 81.1334),
  Place('Pelmadulla', 'පැල්මඩුල්ල', 6.6345, 80.5300),
  Place('Kuruwita', 'කුරුවිට', 6.8218, 80.3615),
  Place('Eheliyagoda', 'ඇහැළියගොඩ', 6.8486, 80.2600),
  Place('Kahawatta', 'කහවත්ත', 6.5755, 80.5746),
  Place('Godakawela', 'ගොඩකවැල', 6.5049, 80.6521),
  Place('Kalawana', 'කලවාන', 6.5317, 80.3965),
  Place('Mawanella', 'මාවනැල්ල', 7.2310, 80.4777),
  Place('Rambukkana', 'රඹුක්කන', 7.2792, 80.3834),
  Place('Warakapola', 'වරකාපොල', 7.2268, 80.1959),
  Place('Ruwanwella', 'රුවන්වැල්ල', 7.0459, 80.2537),
  Place('Deraniyagala', 'දැරණියගල', 6.9349, 80.3380),
  Place('Yatiyantota', 'යටියන්තොට', 7.0289, 80.2955),
  Place('Dehiowita', 'දෙහිඕවිට', 6.9639, 80.2642),
  Place('Galigamuwa', 'ගලිගමුව', 7.2359, 80.3116),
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
