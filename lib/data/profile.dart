/// A saved person: only the birth details are stored. The horoscope is
/// recalculated from these every time it is opened.
library;

import '../engine/horoscope.dart';
import 'relation.dart';

enum Gender { male, female }

class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.gender,
    required this.year,
    required this.month,
    required this.day,
    this.hour,
    this.minute,
    required this.placeName,
    required this.lat,
    required this.lon,
    this.timeZone = 'Asia/Colombo',
    required this.createdAt,
    this.relation,
    this.notify = true,
  });

  final String id;
  final String name;
  final Gender gender;
  final int year, month, day;

  /// Null when the birth time is not known.
  final int? hour, minute;
  final String placeName;
  final double lat, lon;
  final String timeZone;
  final DateTime createdAt;

  /// Me, mother, child ... (null for charts saved before this existed).
  final Relation? relation;

  /// Send this person's palapala every morning.
  final bool notify;

  bool get timeKnown => hour != null && minute != null;

  /// Same person with a different "who is this".
  Profile withRelation(Relation? r) => Profile(
        id: id,
        name: name,
        gender: gender,
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        placeName: placeName,
        lat: lat,
        lon: lon,
        timeZone: timeZone,
        createdAt: createdAt,
        relation: r,
        notify: notify,
      );

  BirthInput toBirthInput() => BirthInput(
        name: name,
        year: year,
        month: month,
        day: day,
        hour: hour ?? 12,
        minute: minute ?? 0,
        lat: lat,
        lon: lon,
        placeName: placeName,
        timeZone: timeZone,
        timeKnown: timeKnown,
        female: gender == Gender.female,
      );

  String get dateText =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  String get timeText => timeKnown
      ? '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}'
      : '';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gender': gender.name,
        'date': dateText,
        'time': timeKnown ? timeText : null,
        'place': placeName,
        'lat': lat,
        'lon': lon,
        'tz': timeZone,
        'created': createdAt.toIso8601String(),
        if (relation != null) 'relation': relation!.name,
        'notify': notify,
      };

  factory Profile.fromJson(Map<String, dynamic> j) {
    final d = (j['date'] as String).split('-').map(int.parse).toList();
    final t = (j['time'] as String?)?.split(':').map(int.parse).toList();
    return Profile(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      gender: j['gender'] == 'female' ? Gender.female : Gender.male,
      year: d[0],
      month: d[1],
      day: d[2],
      hour: t?[0],
      minute: t?[1],
      placeName: j['place'] as String? ?? '',
      lat: (j['lat'] as num).toDouble(),
      lon: (j['lon'] as num).toDouble(),
      timeZone: j['tz'] as String? ?? 'Asia/Colombo',
      createdAt: DateTime.tryParse(j['created'] as String? ?? '') ?? DateTime.now(),
      relation: Relation.byName(j['relation'] as String?),
      notify: j['notify'] as bool? ?? true,
    );
  }
}
