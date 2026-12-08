/// Who a saved chart belongs to (me, my mother, my child ...). Used to
/// label the family's charts and their daily notifications.
library;

import '../i18n/lang.dart';

enum Relation {
  self('මම', 'Me', 'நான்'),
  spouse('බිරිඳ / සැමියා', 'Spouse', 'கணவன் / மனைவி'),
  child('දරුවා', 'Child', 'குழந்தை'),
  mother('අම්මා', 'Mother', 'அம்மா'),
  father('තාත්තා', 'Father', 'அப்பா'),
  sibling('සහෝදරයා / සහෝදරිය', 'Brother / sister', 'சகோதரன் / சகோதரி'),
  relative('ඥාතියෙක්', 'Relative', 'உறவினர்'),
  friend('යාළුවෙක්', 'Friend', 'நண்பர்');

  const Relation(this.si, this.en, this.ta);
  final String si, en, ta;

  String get loc => tr(si, en, ta);

  static Relation? byName(String? n) {
    for (final r in values) {
      if (r.name == n) return r;
    }
    return null;
  }
}

/// Charts whose daily palapala goes out as a notification.
const int maxNotifyProfiles = 6;
