/// "මට මතක් කරන්න" on a good time, and the list of saved ones.
library;

import 'package:flutter/material.dart';

import '../engine/muhurta.dart';
import '../engine/panchanga.dart';
import '../i18n/lang.dart';
import '../notify/nakath_reminders.dart';
import '../notify/notify_service.dart';
import '../notify/reschedule.dart';
import 'app_scope.dart';
import 'theme.dart';

NakathReminder reminderOf(MuhurtaEvent e, MuhurtaWindow w) {
  const place = LithaPlace();
  return NakathReminder(title: tr(e.si, e.en, e.ta), start: localTime(place, w.span.start), end: localTime(place, w.span.end));
}

Future<void> _toggle(BuildContext context, NakathReminder r) async {
  final messenger = ScaffoldMessenger.of(context);
  final store = AppScope.of(context);
  final adding = !NakathReminders.instance.has(r);
  final ok = await NakathReminders.instance.toggle(r);
  if (!ok) {
    messenger.showSnackBar(SnackBar(
        content: Text(tr('මතක් කිරීම් ${NakathReminders.maxItems} ක් තියෙනවා. එකක් අයින් කරලා ආයෙ බලන්න.',
            'You already have ${NakathReminders.maxItems} reminders. Remove one first.', 'ஏற்கனவே ${NakathReminders.maxItems} நினைவூட்டல்கள் உள்ளன. ஒன்றை நீக்குங்கள்.'))));
    return;
  }
  await rescheduleNotifications(store);
  if (adding) {
    messenger.showSnackBar(SnackBar(
        content: Text(tr('හරි! කලින් දවසේ හවස 6 ටයි, පැයකට කලිනුයි මතක් කරනවා.', 'Done! We\'ll remind you at 6 pm the day before and one hour before.',
            'சரி! முந்தைய நாள் மாலை 6 மணிக்கும் ஒரு மணி நேரம் முன்பும் நினைவூட்டுவோம்.'))));
  }
}

class RemindButton extends StatelessWidget {
  const RemindButton({super.key, required this.event, required this.window});
  final MuhurtaEvent event;
  final MuhurtaWindow window;

  @override
  Widget build(BuildContext context) {
    if (!NotifyService.instance.supported) return const SizedBox.shrink();
    final r = reminderOf(event, window);
    return ListenableBuilder(
      listenable: NakathReminders.instance,
      builder: (context, _) {
        final on = NakathReminders.instance.has(r);
        return TextButton.icon(
          onPressed: () => _toggle(context, r),
          icon: Icon(on ? Icons.notifications_active : Icons.notification_add_outlined, size: 18),
          label: Text(on ? tr('මතක් කරනවා', 'Reminder set', 'நினைவூட்டல் உள்ளது') : tr('මට මතක් කරන්න', 'Remind me', 'எனக்கு நினைவூட்டு')),
        );
      },
    );
  }
}

/// The saved times, on top of the nakath page.
class SavedRemindersCard extends StatelessWidget {
  const SavedRemindersCard({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: NakathReminders.instance,
        builder: (context, _) {
          final items = NakathReminders.instance.items;
          if (items.isEmpty) return const SizedBox.shrink();
          String two(int n) => n.toString().padLeft(2, '0');
          return Card(
            key: const Key('saved_reminders'),
            child: ExpansionTile(
              leading: const Icon(Icons.notifications_active, color: brandGold),
              title: Text(tr('මතක් කරන නැකත් ${items.length}', '${items.length} saved good times', 'சேமித்த நல்ல நேரங்கள் ${items.length}'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              children: [
                for (final r in items)
                  ListTile(
                    dense: true,
                    title: Text(r.title),
                    subtitle: Text('${monthL[r.start.month - 1]} ${r.start.day} · ${weekdayL[r.start.weekday]} · '
                        '${two(r.start.hour)}:${two(r.start.minute)} - ${two(r.end.hour)}:${two(r.end.minute)}'),
                    trailing: IconButton(
                      tooltip: tr('අයින් කරන්න', 'Remove', 'நீக்கு'),
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _toggle(context, r),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}
