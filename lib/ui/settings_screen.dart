import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../notify/notify_service.dart';
import '../notify/reschedule.dart';
import 'app_scope.dart';
import 'theme.dart';
import '../i18n/lang.dart';
import 'look.dart';
import '../share/share_card.dart';
import '../app_info.dart';

/// Opens the policy page in the browser; shows the address if that fails.
Future<void> _openPrivacyPolicy(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(privacyPolicyUrl), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!opened) messenger.showSnackBar(const SnackBar(content: Text(privacyPolicyUrl)));
}

/// Backup (export / import) and about / licences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
          key: const Key('invite'),
          leading: const Icon(Icons.group_add_outlined),
          title: Text(tr('යාළුවන්ට කියන්න', 'Invite friends', 'நண்பர்களை அழைக்கவும்')),
          subtitle: Text(tr('Share කළාම ඔයාට කාසි ${CoinRules.shareBonus} (දවසට ${CoinRules.sharesPerDay} පාරක්). ඔයාගේ link එකෙන් install කරන යාළුවාට කාසි ${CoinRules.friendBonus}.',
              'Share and get ${CoinRules.shareBonus} coins (${CoinRules.sharesPerDay} times a day). A friend who installs from your link gets ${CoinRules.friendBonus} coins.',
              'பகிர்ந்தால் ${CoinRules.shareBonus} நாணயங்கள். உங்கள் இணைப்பில் நிறுவும் நண்பருக்கு ${CoinRules.friendBonus} நாணயங்கள்.')),
          trailing: const Icon(Icons.share),
          onTap: () => shareInvite(context),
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
      ListenableBuilder(
        listenable: AppLook.instance,
        builder: (context, _) => Card(
        child: Column(children: [
          ListTile(
            key: const Key('palette'),
            leading: const Icon(Icons.palette_outlined),
            title: Text(tr('පාට', 'Colours', 'நிறம்')),
            subtitle: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in AppPalette.values)
                ChoiceChip(
                  key: Key('palette-${p.name}'),
                  avatar: CircleAvatar(backgroundColor: p.top),
                  label: Text(p.loc),
                  selected: AppLook.instance.palette == p,
                  onSelected: (_) => AppLook.instance.set(palette: p),
                ),
            ]),
          ),
          SwitchListTile(
            key: const Key('south_chart'),
            secondary: const Icon(Icons.grid_view),
            title: Text(tr('දකුණු ඉන්දියානු කේන්දර හැඩය', 'South Indian chart style', 'தென்னிந்திய ஜாதகக் கட்டம்')),
            subtitle: Text(tr('කොටු 12 ක හතරැස් කේන්දරය (දෙමළ / මලයාලම් ක්‍රමය)', 'Square chart with fixed signs (Tamil / Malayalam style)', 'நிலையான ராசிகளுடன் சதுரக் கட்டம்')),
            value: AppLook.instance.southChart,
            onChanged: (v) => AppLook.instance.set(southChart: v),
          ),
          ListTile(
            key: const Key('text_size'),
            leading: const Icon(Icons.format_size),
            title: Text(tr('අකුරු ප්‍රමාණය', 'Text size', 'எழுத்து அளவு')),
            trailing: DropdownButton<TextSize>(
              value: AppLook.instance.textSize,
              underline: const SizedBox.shrink(),
              items: [for (final t in TextSize.values) DropdownMenuItem(value: t, child: Text(t.loc))],
              onChanged: (t) => AppLook.instance.set(textSize: t),
            ),
          ),
        ]),
      ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListenableBuilder(
          listenable: NotifyService.instance,
          builder: (context, _) {
            final n = NotifyService.instance;
            Future<void> set({bool? daily, bool? events, int? hour, bool? rahu, bool? birthdays, bool? evening}) async {
              await n.update(daily: daily, events: events, hour: hour, rahu: rahu, birthdays: birthdays, evening: evening);
              await rescheduleNotifications(store);
            }

            return Column(children: [
              SwitchListTile(
                key: const Key('notify_daily'),
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(tr('උදේට අද දවස ගැන පණිවිඩය', 'Morning forecast', 'காலை பலன்')),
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
                key: const Key('notify_evening'),
                secondary: const Icon(Icons.nightlight_outlined),
                title: Text(tr('හවසට හෙට දවස ගැන', 'Tomorrow, each evening', 'மாலையில் நாளைய பலன்')),
                subtitle: Text(tr('හැමදාම හවස 7.30 ට හෙට දවස කොහොමද කියලා කියනවා', 'Every evening at 7.30, how your next day looks', 'தினமும் மாலை 7.30க்கு நாளைய நாள் எப்படி என்று சொல்லும்')),
                value: n.evening ?? false,
                onChanged: (v) => set(evening: v),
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
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('notify_rahu'),
                secondary: const Icon(Icons.timer_outlined),
                title: Text(tr('රාහු කාලය එන්න කලින්', 'Before Rahu kalam', 'ராகு காலத்திற்கு முன்')),
                subtitle: Text(tr('රාහු කාලය පටන් ගන්න විනාඩි 15 කට කලින් මතක් කරනවා', 'Reminds you 15 minutes before Rahu kalam starts', 'ராகு காலம் தொடங்க 15 நிமிடம் முன் நினைவூட்டும்')),
                value: n.rahu,
                onChanged: (v) => set(rahu: v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('notify_birthdays'),
                secondary: const Icon(Icons.cake_outlined),
                title: Text(tr('උපන්දින', 'Birthdays', 'பிறந்தநாட்கள்')),
                subtitle: Text(tr('පවුලේ අයගේ උපන්දිනේ උදේ මතක් කරනවා', 'Reminds you on the morning of a family member\'s birthday', 'குடும்பத்தினரின் பிறந்தநாள் காலையில் நினைவூட்டும்')),
                value: n.birthdays,
                onChanged: (v) => set(birthdays: v),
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
            subtitle: Text(tr('හඳහන් ඔක්කොම backup එකක් විදියට copy කරන්න', 'Copy all charts as JSON', 'எல்லா ஜாதகங்களையும் JSON ஆக நகலெடு')),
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
            subtitle: Text(tr('කලින් copy කරපු backup එක paste කරන්න', 'Paste the JSON you copied before', 'முன்பு நகலெடுத்த JSON-ஐ ஒட்டுங்கள்')),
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
            subtitle: Text(tr(
              'නම, උපන් දිනය, වේලාව, ස්ථානය මේ phone එකේ විතරයි තියෙන්නේ. අපි ඒවා කිසිම server එකකට යවන්නේ නැහැ. '
                  'නමුත් දැන්වීම් (Google AdMob) පෙන්වන්න Google එකට phone එකේ advertising ID, IP ලිපිනය වගේ device තොරතුරු යනවා. '
                  '${onIPhone ? 'iPhone Settings → Privacy & Security → Tracking වලින් මේක පාලනය කරන්න පුළුවන්.' : 'Android Settings → Google → Ads වලින් advertising ID එක reset/delete කරන්න පුළුවන්.'}',
              'Your name, birth date, time and place stay only on this phone. We do not send them to any server. '
                  'To show ads, Google AdMob receives device data such as the advertising ID and IP address. '
                  '${onIPhone ? 'You can control this in iPhone Settings → Privacy & Security → Tracking.' : 'You can reset or delete the advertising ID in Android Settings → Google → Ads.'}',
              'பெயர், பிறந்த தேதி, நேரம், இடம் இந்த தொலைபேசியில் மட்டுமே இருக்கும். அவற்றை நாங்கள் எந்த சேவையகத்திற்கும் அனுப்புவதில்லை. '
                  'விளம்பரங்களுக்காக Google AdMob விளம்பர ID, IP முகவரி போன்ற சாதனத் தகவல்களைப் பெறுகிறது. '
                  '${onIPhone ? 'iPhone Settings → Privacy & Security → Tracking இல் இதைக் கட்டுப்படுத்தலாம்.' : 'Android Settings → Google → Ads இல் விளம்பர ID-ஐ மீட்டமைக்கலாம் அல்லது நீக்கலாம்.'}')),
          ),
          ListTile(
            key: const Key('privacy_policy'),
            leading: const Icon(Icons.policy_outlined),
            title: Text(tr('පෞද්ගලිකත්ව ප්‍රතිපත්තිය (Privacy policy)', 'Privacy policy', 'தனியுரிமைக் கொள்கை')),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openPrivacyPolicy(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(tr('ගණනය කිරීම', 'Calculation', 'கணக்கீடு')),
            subtitle: Text(tr('Swiss Ephemeris (Moshier), ලාහිරි අයනාංශය, මධ්‍යම රාහු, විංශෝත්තරී දශා.', 'Swiss Ephemeris (Moshier), Lahiri ayanamsha, mean Rahu, Vimshottari dasha.', 'Swiss Ephemeris (Moshier), லாஹிரி அயனாம்சம், சராசரி ராகு, விம்சோத்தரி தசை.')),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Licences'),
            subtitle: Text(tr('Swiss Ephemeris © Astrodienst AG (AGPL). ස්ථාන දත්ත: GeoNames (CC BY 4.0), madurapa/sri-lanka-provinces-districts-cities (MIT).', 'Swiss Ephemeris © Astrodienst AG (AGPL). Place data: GeoNames (CC BY 4.0), madurapa/sri-lanka-provinces-districts-cities (MIT).', 'Swiss Ephemeris © Astrodienst AG (AGPL). இட தரவு: GeoNames (CC BY 4.0), madurapa/sri-lanka-provinces-districts-cities (MIT).')),
            onTap: () => showLicensePage(context: context, applicationName: appName),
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
