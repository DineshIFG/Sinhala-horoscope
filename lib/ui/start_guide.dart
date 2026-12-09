/// "How to start" card on the home page: the first steps for a new user
/// (language, own birth details, family, morning notifications). It goes
/// away once every step is done, or when the user hides it.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/profile.dart';
import '../data/relation.dart';
import '../i18n/lang.dart';
import '../notify/notify_service.dart';

class StartGuide extends ChangeNotifier {
  StartGuide._();
  static final StartGuide instance = StartGuide._();

  static const _kHidden = 'guide_hidden';
  static const _kNotify = 'guide_notify_done';

  bool hidden = false;
  bool notifyDone = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    hidden = p.getBool(_kHidden) ?? false;
    notifyDone = p.getBool(_kNotify) ?? false;
    notifyListeners();
  }

  Future<void> hide() async {
    hidden = true;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_kHidden, true);
  }

  /// Turns the morning notification on and asks the phone's permission.
  Future<void> turnOnNotifications() async {
    notifyDone = true;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_kNotify, true);
    await NotifyService.instance.update(daily: true);
    await NotifyService.instance.askPermission();
  }
}

/// The saved chart marked "me" (null when none is marked).
Profile? myProfile(List<Profile> all) => all.where((p) => p.relation == Relation.self).firstOrNull;

/// Everyone except "me".
List<Profile> familyProfiles(List<Profile> all) => all.where((p) => p.relation != Relation.self).toList();

class GuideStep {
  const GuideStep(this.title, this.hint, this.done, {this.action, this.onTap});
  final String title, hint;
  final bool done;
  final String? action;
  final VoidCallback? onTap;
}

/// The checklist card. [onAddMe] / [onAddFamily] open the form.
class StartGuideCard extends StatelessWidget {
  const StartGuideCard({super.key, required this.profiles, required this.onAddMe, required this.onAddFamily});

  final List<Profile> profiles;
  final VoidCallback onAddMe, onAddFamily;

  @override
  Widget build(BuildContext context) {
    final g = StartGuide.instance;
    final steps = [
      GuideStep(tr('භාෂාව තෝරන්න', 'Choose your language', 'மொழியைத் தேர்ந்தெடுக்கவும்'),
          tr('පස්සේ සැකසුම් වලින් වෙනස් කරන්නත් පුළුවන්.', 'You can change it later in Settings.', 'பின்னர் அமைப்புகளில் மாற்றலாம்.'), true),
      GuideStep(tr('ඔයාගේ උපන් විස්තර දාන්න', 'Add your birth details', 'உங்கள் பிறப்பு விவரங்களைச் சேர்க்கவும்'),
          tr('උපන් දිනය, වෙලාව, උපන් ගම. එක පාරක් දැම්මම ඇති.', 'Date, time and place of birth. Just once.', 'பிறந்த தேதி, நேரம், இடம். ஒரு முறை போதும்.'),
          myProfile(profiles) != null,
          action: tr('දාන්න', 'Add', 'சேர்'), onTap: onAddMe),
      GuideStep(tr('පවුලේ අය එකතු කරන්න', 'Add your family', 'குடும்பத்தினரைச் சேர்க்கவும்'),
          tr('අම්මා, තාත්තා, දරුවෝ... එයාලගේ අද දවසත් බලන්න පුළුවන්.', 'Mother, father, children... see their day too.', 'அம்மா, அப்பா, குழந்தைகள்... அவர்களின் நாளையும் பாருங்கள்.'),
          familyProfiles(profiles).isNotEmpty,
          action: tr('එකතු කරන්න', 'Add', 'சேர்'), onTap: onAddFamily),
      GuideStep(tr('උදේට පණිවිඩය on කරන්න', 'Turn on the morning message', 'காலை அறிவிப்பை இயக்கவும்'),
          tr('හැමදාම උදේ අද දවස ගැන කෙටි පණිවිඩයක් (notification) එනවා.', 'A short note about the day arrives every morning.', 'தினமும் காலை அன்றைய நாள் பற்றிய குறிப்பு வரும்.'),
          g.notifyDone,
          action: tr('On කරන්න', 'Turn on', 'இயக்கு'), onTap: g.turnOnNotifications),
    ];
    final done = steps.where((s) => s.done).length;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('start_guide'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(tr('පටන් ගන්න හැටි', 'How to start', 'எப்படித் தொடங்குவது'),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Text('$done / ${steps.length}', style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
            IconButton(
              key: const Key('guide_hide'),
              tooltip: tr('වහන්න', 'Hide', 'மறை'),
              icon: const Icon(Icons.close, size: 20),
              onPressed: g.hide,
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: done / steps.length, minHeight: 6),
            ),
          ),
          for (final (i, s) in steps.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: s.done ? scheme.primary : scheme.surfaceContainerHighest,
                  child: s.done
                      ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
                      : Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: s.done ? scheme.onSurfaceVariant : scheme.onSurface,
                        )),
                    Text(s.hint, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ]),
                ),
                if (!s.done && s.action != null)
                  TextButton(key: Key('guide_step_${i + 1}'), onPressed: s.onTap, child: Text(s.action!)),
              ]),
            ),
        ]),
      ),
    );
  }
}
