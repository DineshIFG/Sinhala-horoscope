import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../data/profile.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import 'app_scope.dart';
import 'porondam_screen.dart';
import 'profile_form_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import '../i18n/lang.dart';

final Map<String, Horoscope> _cache = {};

/// Horoscope for a profile, cached by its saved details.
Horoscope horoscopeOf(Profile p) {
  final key = p.toJson().toString();
  return _cache[key] ??= calculateHoroscope(p.toBirthInput(), SwephEphemeris());
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _ProfilesPage(),
      const TodayScreen(),
      const PorondamScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: pages[_tab]),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              key: const Key('add-profile'),
              onPressed: () => openNewProfile(context),
              icon: const Icon(Icons.add),
              label: Text(tr('අලුත් හඳහනක්', 'New chart', 'புதிய ஜாதகம்')),
            )
          : null,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Small banner only on the charts list (not Today/Matching/Settings).
          if (_tab == 0) const AdBanner(),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.auto_awesome_outlined),
                  selectedIcon: const Icon(Icons.auto_awesome),
                  label: tr('හඳහන්', 'Charts', 'ஜாதகங்கள்')),
              NavigationDestination(
                  icon: const Icon(Icons.wb_sunny_outlined),
                  selectedIcon: const Icon(Icons.wb_sunny),
                  label: tr('අද', 'Today', 'இன்று')),
              NavigationDestination(
                  icon: const Icon(Icons.favorite_border),
                  selectedIcon: const Icon(Icons.favorite),
                  label: tr('පොරොන්දම්', 'Matching', 'பொருத்தம்')),
              NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: tr('සැකසුම්', 'Settings', 'அமைப்புகள்')),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the form, saves the new profile and shows its horoscope.
Future<void> openNewProfile(BuildContext context) async {
  final store = AppScope.of(context);
  final p = await Navigator.of(context).push<Profile>(
    MaterialPageRoute(builder: (_) => const ProfileFormScreen()),
  );
  if (p == null || !context.mounted) return;
  await store.save(p);
  if (!context.mounted) return;
  openResult(context, p);
}

Future<void> openResult(BuildContext context, Profile p) async {
  if (!await ensureChartView(context, p.id, name: p.name) || !context.mounted) return;
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ResultScreen(profile: p, horoscope: horoscopeOf(p))),
  );
}

class _ProfilesPage extends StatelessWidget {
  const _ProfilesPage();

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final theme = Theme.of(context);
    final items = store.items;
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: _Hero(count: items.length),
        ),
      ),
      if (items.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.brightness_5_outlined, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.4)),
              const SizedBox(height: 16),
              Text(tr('තවම හඳහන් නැහැ', 'No charts yet', 'இன்னும் ஜாதகங்கள் இல்லை'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                tr('උපන් දිනය, වේලාව සහ ස්ථානය දාලා ඔබේ පළමු හඳහන හදන්න. පවුලේ අයගේ හඳහනුත් එකතු කළාම හැමදාම උදේ එයාලගේ පලාපලත් notification එකක් විදියට එනවා.', 'Enter the birth date, time and place to make your first chart. Add your family\'s charts too: each morning their forecasts arrive as notifications.', 'பிறந்த தேதி, நேரம், இடம் கொடுத்து உங்கள் முதல் ஜாதகத்தை உருவாக்குங்கள். குடும்பத்தினரின் ஜாதகங்களையும் சேர்த்தால் தினமும் காலை அவர்களின் பலன்களும் அறிவிப்பாக வரும்.'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ]),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ProfileCard(profile: items[i]),
          ),
        ),
    ]);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: headerGradient(scheme),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('LagnaChat',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              count == 0 ? tr('ලග්න පලාපල, දශා සහ පොරොන්දම්', 'Lagna forecasts, dasha and matching', 'லக்ன பலன், தசை, பொருத்தம்') : tr('සුරැකි හඳහන් $count ක්', '$count saved charts', 'சேமித்த ஜாதகங்கள்: $count'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
            ),
          ]),
        ),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: brandGold, width: 2),
          ),
          child: ClipOval(
            child: Image.asset('assets/icon/logo_256.png', key: const Key('home-logo'), fit: BoxFit.cover),
          ),
        ),
      ]),
    );
  }
}

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Horoscope? h;
    try {
      h = horoscopeOf(profile);
    } catch (_) {}
    final name = profile.name.isEmpty ? tr('නමක් නැත', 'No name', 'பெயர் இல்லை') : profile.name;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openResult(context, profile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                name.characters.first,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${profile.dateText}  ${profile.timeKnown ? profile.timeText : tr('(වේලාව නොදනී)', '(time unknown)', '(நேரம் தெரியாது)')}',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (h != null) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    if (profile.relation != null) _Chip(profile.relation!.loc),
                    if (h.lagnaRashi != null) _Chip(tr('ලග්නය ${rashiL[h.lagnaRashi!]}', 'Lagna ${rashiL[h.lagnaRashi!]}', 'லக்னம் ${rashiL[h.lagnaRashi!]}')),
                    _Chip(nakathL[h.janmaNakath]),
                  ]),
                ],
              ]),
            ),
            if (profile.notify)
              Icon(Icons.notifications_active_outlined, size: 18, color: scheme.primary.withValues(alpha: 0.6)),
            PopupMenuButton<String>(
              onSelected: (v) => _menu(context, v),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(tr('වෙනස් කරන්න', 'Edit', 'திருத்து'))),
                PopupMenuItem(value: 'delete', child: Text(tr('මකන්න', 'Delete', 'நீக்கு'))),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, String v) async {
    final store = AppScope.of(context);
    if (v == 'edit') {
      final p = await Navigator.of(context).push<Profile>(
        MaterialPageRoute(builder: (_) => ProfileFormScreen(initial: profile)),
      );
      if (p != null) await store.save(p);
    } else if (v == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(tr('හඳහන මකන්නද?', 'Delete this chart?', 'இந்த ஜாதகத்தை நீக்கவா?')),
          content: Text(tr('"${profile.name}" ගේ හඳහන මෙම දුරකථනයෙන් මැකේ.', 'The chart of "${profile.name}" will be removed from this phone.', '"${profile.name}" ஜாதகம் இந்த தொலைபேசியிலிருந்து நீக்கப்படும்.')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('එපා', 'Cancel', 'வேண்டாம்'))),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('මකන්න', 'Delete', 'நீக்கு'))),
          ],
        ),
      );
      if (ok == true) await store.delete(profile.id);
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: brandGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurface)),
    );
  }
}
