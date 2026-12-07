import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../notify/notify_service.dart';
import '../notify/reschedule.dart';
import 'app_scope.dart';
import 'theme.dart';
import '../i18n/lang.dart';

/// Backup (export / import) and about / licences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Public source code link (AGPL). Change to your GitHub repo.
  static const sourceUrl = 'https://github.com/<your-account>/hadahana';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppScope.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 32), children: [
      Text(tr('සැකසුම්', 'Settings', 'அமைப்புகள்'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      Card(
        child: ListenableBuilder(
          listenable: CoinWallet.instance,
          builder: (context, _) => ListTile(
            key: const Key('settings_coins'),
            leading: const Icon(Icons.monetization_on, color: brandGold),
            title: Text(tr('කාසි ${CoinWallet.instance.balance}', '${CoinWallet.instance.balance} coins', '${CoinWallet.instance.balance} நாணயங்கள்')),
            subtitle: Text(tr('Ad බලලා කාසි ගන්න. කාසි වලින් PDF වගේ අමතර දේවල් unlock කරන්න.', 'Watch ads to get coins. Use coins to unlock extras like the PDF.', 'விளம்பரம் பார்த்து நாணயங்கள் பெறுங்கள். PDF போன்ற கூடுதல் அம்சங்களைத் திறக்க பயன்படுத்துங்கள்.')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showCoinSheet(context),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          key: const Key('language'),
          leading: const Icon(Icons.translate),
          title: Text(tr('භාෂාව', 'Language', 'மொழி')),
          subtitle: Text(tr('මෙනු සහ නම් පමණි; පලාපල සිංහලෙන්', 'Menus and names only; forecasts stay in Sinhala',
              'மெனுக்கள், பெயர்கள் மட்டும்; பலன்கள் சிங்களத்தில்')),
          trailing: DropdownButton<Lang>(
            value: lang,
            underline: const SizedBox.shrink(),
            items: [for (final l in Lang.values) DropdownMenuItem(value: l, child: Text(l.label))],
            onChanged: (l) => LangController.instance.set(l!),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListenableBuilder(
          listenable: NotifyService.instance,
          builder: (context, _) {
            final n = NotifyService.instance;
            Future<void> set({bool? daily, bool? events, int? hour}) async {
              await n.update(daily: daily, events: events, hour: hour);
              await rescheduleNotifications(store);
            }

            return Column(children: [
              SwitchListTile(
                key: const Key('notify_daily'),
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(tr('උදේ පලාපල', 'Morning forecast', 'காலை பலன்')),
                subtitle: Text(tr('හැමදාම උදේ ${n.hour.toString().padLeft(2, '0')}:00 ට පළමු හඳහනේ අද පලාපල', 'Every morning at ${n.hour.toString().padLeft(2, '0')}:00, today for your first chart', 'தினமும் காலை ${n.hour.toString().padLeft(2, '0')}:00 மணிக்கு முதல் ஜாதகத்தின் இன்றைய பலன்')),
                value: n.daily,
                onChanged: (v) => set(daily: v),
              ),
              if (n.daily)
                ListTile(
                  leading: const SizedBox(width: 24),
                  title: Text(tr('වේලාව වෙනස් කරන්න', 'Change the time', 'நேரத்தை மாற்று')),
                  onTap: () async {
                    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: n.hour, minute: 0));
                    if (t != null) await set(hour: t.hour);
                  },
                ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('notify_events'),
                secondary: const Icon(Icons.event_note_outlined),
                title: Text(tr('පොහොය හා ග්‍රහ මාරු', 'Poya and planet changes', 'பௌர்ணமி மற்றும் கிரகப் பெயர்ச்சி')),
                subtitle: Text(tr('පොහොයට හා ශනි, ගුරු, රාහු මාරු වෙන්න කලින් දවසේ මතක් කරනවා', 'Reminds you the day before a poya and before Saturn, Jupiter or Rahu change sign', 'பௌர்ணமி மற்றும் சனி, குரு, ராகு பெயர்ச்சிக்கு முந்தைய நாள் நினைவூட்டும்')),
                value: n.events,
                onChanged: (v) => set(events: v),
              ),
            ]);
          },
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: const Text('Backup (export)'),
            subtitle: Text(tr('හඳහන් සියල්ල JSON ලෙස copy කරන්න', 'Copy all charts as JSON', 'எல்லா ஜாதகங்களையும் JSON ஆக நகலெடு')),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: store.exportJson()));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('හඳහන් ${store.items.length} ක් copy කළා. ආරක්ෂිත තැනක paste කරන්න.', 'Copied ${store.items.length} charts. Paste them somewhere safe.', '${store.items.length} ஜாதகங்கள் நகலெடுக்கப்பட்டன. பாதுகாப்பான இடத்தில் ஒட்டுங்கள்.'))),
                );
              }
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Restore (import)'),
            subtitle: Text(tr('කලින් copy කළ JSON එක paste කරන්න', 'Paste the JSON you copied before', 'முன்பு நகலெடுத்த JSON-ஐ ஒட்டுங்கள்')),
            onTap: () => _import(context),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(tr('පෞද්ගලිකත්වය', 'Privacy', 'தனியுரிமை')),
            subtitle: Text(tr('උපන් විස්තර මෙම දුරකථනයේ පමණක් සුරැකේ. කිසිම සේවාදායකයකට යවන්නේ නැත.', 'Birth details are saved only on this phone. Nothing is sent to any server.', 'பிறப்பு விவரங்கள் இந்த தொலைபேசியில் மட்டுமே சேமிக்கப்படும். எந்த சேவையகத்திற்கும் அனுப்பப்படாது.')),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(tr('ගණනය කිරීම', 'Calculation', 'கணக்கீடு')),
            subtitle: Text(tr('Swiss Ephemeris (Moshier), ලාහිරි අයනාංශය, මධ්‍යම රාහු, විංශෝත්තරී දශා.', 'Swiss Ephemeris (Moshier), Lahiri ayanamsha, mean Rahu, Vimshottari dasha.', 'Swiss Ephemeris (Moshier), லாஹிரி அயனாம்சம், சராசரி ராகு, விம்சோத்தரி தசை.')),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Source code (AGPL-3.0)'),
            subtitle: const Text(sourceUrl),
            onTap: () => Clipboard.setData(const ClipboardData(text: sourceUrl)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Licences'),
            subtitle: Text(tr('Swiss Ephemeris © Astrodienst AG (AGPL). ස්ථාන දත්ත: GeoNames (CC BY 4.0).', 'Swiss Ephemeris © Astrodienst AG (AGPL). Place data: GeoNames (CC BY 4.0).', 'Swiss Ephemeris © Astrodienst AG (AGPL). இட தரவு: GeoNames (CC BY 4.0).')),
            onTap: () => showLicensePage(context: context, applicationName: 'LagnaChat'),
          ),
        ]),
      ),
    ]);
  }

  Future<void> _import(BuildContext context) async {
    final store = AppScope.of(context);
    final ctrl = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Restore'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: InputDecoration(hintText: tr('JSON එක මෙතන paste කරන්න', 'Paste the JSON here', 'JSON-ஐ இங்கே ஒட்டுங்கள்')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('එපා', 'Cancel', 'வேண்டாம்'))),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Import')),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final n = await store.importJson(raw);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('අලුත් හඳහන් $n ක් එකතු කළා.', 'Added $n new charts.', '$n புதிய ஜாதகங்கள் சேர்க்கப்பட்டன.'))));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('JSON එක කියවන්න බැහැ.', 'Could not read the JSON.', 'JSON-ஐப் படிக்க முடியவில்லை.'))));
      }
    }
  }
}
