import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../data/profile.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import '../data/avurudu.dart';
import '../notify/notify_open.dart';
import 'app_scope.dart';
import 'avurudu_screen.dart';
import 'diary_screen.dart';
import 'family_today_card.dart';
import 'porondam_screen.dart';
import 'profile_form_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import 'ask_tab.dart';
import 'muhurta_screen.dart';
import 'palm_screen.dart';
import 'start_guide.dart';
import '../chat/answers_si.dart';
import '../chat/chat_day.dart';
import '../data/relation.dart';
import '../engine/constants.dart';
import '../palapala/palapala.dart';
import '../i18n/lang.dart';
import '../app_info.dart';

final Map<String, Horoscope> _cache = {};

/// Horoscope for a profile, cached by its saved details.
Horoscope horoscopeOf(Profile p) {
  final key = p.toJson().toString();
  return _cache[key] ??= calculateHoroscope(p.toBirthInput(), SwephEphemeris());
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialTab});

  /// Defaults to "අද", or "මගේ" while the user's own details are missing.
  final int? initialTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Bottom tabs, in order.
abstract final class HomeTab {
  static const today = 0, me = 1, family = 2, matching = 3, ask = 4;
}

class _HomeScreenState extends State<HomeScreen> {
  late int _tab = widget.initialTab ??
      (myProfile(AppScope.of(context).items) == null ? HomeTab.me : HomeTab.today);

  void _go(int i) => setState(() {
        _tab = i;
        // Coming back later from the bottom bar shows today again.
        _todayProfile = null;
        _todayOffset = 0;
      });

  /// Whose day, and which day, the "අද" tab opens on. [_todaySeq] makes a
  /// fresh page each time one is asked for.
  String? _todayProfile;
  int _todayOffset = 0, _todaySeq = 0;

  void _openDay({String? profileId, int offset = 0}) => setState(() {
        _todayProfile = profileId;
        _todayOffset = offset;
        _todaySeq++;
        _tab = HomeTab.today;
      });

  @override
  void initState() {
    super.initState();
    NotifyOpen.instance.addListener(_openFromNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromNotification());
  }

  @override
  void dispose() {
    NotifyOpen.instance.removeListener(_openFromNotification);
    super.dispose();
  }

  /// A notification was tapped: go to the page it is about.
  void _openFromNotification() {
    if (!mounted) return;
    final target = NotifyOpen.instance.take();
    if (target == null) return;
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    final (kind, id) = switch (target.split(':')) {
      [final k, final i] => (k, i),
      _ => (target, null),
    };
    final person = AppScope.of(context).items.where((p) => p.id == id).firstOrNull;
    switch (kind) {
      case NotifyTarget.tomorrow:
        _openDay(offset: 1);
      case NotifyTarget.avurudu:
        final y = currentAvurudu(DateTime.now());
        if (y == null) return _openDay();
        nav.push(MaterialPageRoute(builder: (_) => AvuruduScreen(year: y)));
      case NotifyTarget.nakath:
        nav.push(MaterialPageRoute(builder: (_) => const MuhurtaScreen()));
      case 'year' when person != null:
        openResult(context, person, tab: 4);
      default:
        _openDay(profileId: person?.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayScreen(key: ValueKey('today_$_todaySeq'), profileId: _todayProfile, dayOffset: _todayOffset),
      _MePage(onTab: _go),
      _FamilyPage(onOpenDay: (id) => _openDay(profileId: id)),
      const PorondamScreen(),
      const _AskPage(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          const _TopBar(),
          Expanded(child: pages[_tab]),
        ]),
      ),
      floatingActionButton: _tab == HomeTab.family
          ? FloatingActionButton.extended(
              key: const Key('add-profile'),
              onPressed: () => openNewProfile(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(tr('කෙනෙක් එකතු කරන්න', 'Add someone', 'ஒருவரைச் சேர்')),
            )
          : null,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Banner on the today, "me" and family tabs (not on porondam
          // or the question tab, where the user types).
          if (_tab == HomeTab.today || _tab == HomeTab.me || _tab == HomeTab.family) const AdBanner(),
          NavigationBar(
            key: const Key('home_nav'),
            selectedIndex: _tab,
            onDestinationSelected: _go,
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.wb_sunny_outlined),
                  selectedIcon: const Icon(Icons.wb_sunny),
                  label: tr('අද', 'Today', 'இன்று')),
              NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: tr('මගේ', 'Me', 'நான்')),
              NavigationDestination(
                  icon: const Icon(Icons.people_outline),
                  selectedIcon: const Icon(Icons.people),
                  label: tr('පවුල', 'Family', 'குடும்பம்')),
              NavigationDestination(
                  icon: const Icon(Icons.favorite_border),
                  selectedIcon: const Icon(Icons.favorite),
                  label: tr('පොරොන්දම්', 'Matching', 'பொருத்தம்')),
              NavigationDestination(
                  icon: const Icon(Icons.chat_bubble_outline),
                  selectedIcon: const Icon(Icons.chat_bubble),
                  // Short: five labels must fit a 360 dp phone. The page title says
                  // "ප්‍රශ්න අහන්න" in full.
                  label: tr('ප්‍රශ්න', 'Ask', 'கேள்விகள்')),
            ],
          ),
        ],
      ),
    );
  }
}

/// App name, coins and settings, on top of every tab.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: brandGold, width: 1.5)),
          child: ClipOval(child: Image.asset('assets/icon/logo_256.png', key: const Key('home-logo'), fit: BoxFit.cover)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(appName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        const CoinChip(),
        IconButton(
          key: const Key('open_settings'),
          tooltip: tr('සැකසුම්', 'Settings', 'அமைப்புகள்'),
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => Scaffold(appBar: AppBar(), body: const SafeArea(top: false, child: SettingsScreen())),
          )),
        ),
      ]),
    );
  }
}

/// Opens the form, saves the new profile and shows its horoscope.
Future<void> openNewProfile(BuildContext context, {Relation? relation}) async {
  final store = AppScope.of(context);
  final p = await Navigator.of(context).push<Profile>(
    MaterialPageRoute(builder: (_) => ProfileFormScreen(initialRelation: relation)),
  );
  if (p == null || !context.mounted) return;
  await store.save(p);
  if (!context.mounted) return;
  openResult(context, p);
}

Future<void> openResult(BuildContext context, Profile p, {int tab = 0}) async {
  if (!await ensureChartView(context, p.id, name: p.name) || !context.mounted) return;
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ResultScreen(profile: p, horoscope: horoscopeOf(p), initialTab: tab)),
  );
}

/// Page heading used by the home tabs.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
        ],
      ]),
    );
  }
}

/// "මගේ": greeting, the how-to-start guide, my chart and quick actions.
class _MePage extends StatelessWidget {
  const _MePage({required this.onTab});
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = store.items;
    final me = myProfile(items);
    return ListenableBuilder(
      listenable: StartGuide.instance,
      builder: (context, _) {
        final g = StartGuide.instance;
        final allDone = me != null && familyProfiles(items).isNotEmpty && g.notifyDone;
        return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          _Greeting(name: me?.name ?? ''),
          const SizedBox(height: 12),
          if (!g.hidden && !allDone) ...[
            StartGuideCard(
              profiles: items,
              onAddMe: () => openNewProfile(context, relation: Relation.self),
              onAddFamily: () => onTab(HomeTab.family),
            ),
            const SizedBox(height: 12),
          ],
          if (me != null) ...[
            _MyChartCard(profile: me),
            const SizedBox(height: 16),
            _QuickActions(profile: me, onTab: onTab),
          ] else
            _AddMeCard(others: items),
        ]);
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final first = name.trim().split(' ').first;
    return Container(
      key: const Key('greeting'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(gradient: headerGradient(scheme), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          first.isEmpty ? tr('ආයුබෝවන්!', 'Hello!', 'வணக்கம்!') : tr('ආයුබෝවන් $first!', 'Hello $first!', 'வணக்கம் $first!'),
          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          tr('ඔයාගේ හඳහන, අද දවස, පවුලේ අයගේ දවස් සහ පොරොන්දම් එකම තැනක.',
              'Your chart, your day, your family\'s days and matching, all in one place.',
              'உங்கள் ஜாதகம், இன்றைய நாள், குடும்பம், பொருத்தம் எல்லாம் ஒரே இடத்தில்.'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.88), height: 1.45),
        ),
      ]),
    );
  }
}

class _MyChartCard extends StatelessWidget {
  const _MyChartCard({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Horoscope? h;
    try {
      h = horoscopeOf(profile);
    } catch (_) {}
    return Card(
      key: const Key('my_chart'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.person, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('මගේ හඳහන', 'My chart', 'என் ஜாதகம்'), style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                Text(profile.name.isEmpty ? tr('මම', 'Me', 'நான்') : profile.name,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
            IconButton(
              tooltip: tr('විස්තර වෙනස් කරන්න', 'Edit details', 'விவரங்களைத் திருத்து'),
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => editProfile(context, profile),
            ),
          ]),
          if (h != null) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (h.lagnaRashi != null) InfoChip(tr('ලග්නය: ${rashiL[h.lagnaRashi!]}', 'Lagna: ${rashiL[h.lagnaRashi!]}', 'லக்னம்: ${rashiL[h.lagnaRashi!]}')),
              InfoChip(tr('උපන් නැකත: ${nakathL[h.janmaNakath]}', 'Birth star: ${nakathL[h.janmaNakath]}', 'நட்சத்திரம்: ${nakathL[h.janmaNakath]}')),
            ]),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('open_my_chart'),
            onPressed: () => openResult(context, profile),
            icon: const Icon(Icons.auto_awesome),
            label: Text(tr('මගේ හඳහන සහ පලාපල බලන්න', 'See my chart and forecast', 'என் ஜாதகம், பலன் பார்க்க')),
          ),
        ]),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.profile, required this.onTab});
  final Profile profile;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.wb_sunny_outlined, tr('අද මට කොහොමද?', 'How is my day?', 'இன்று எனக்கு எப்படி?'), () => onTab(HomeTab.today)),
      (Icons.chat_bubble_outline, tr('ප්‍රශ්නයක් අහන්න', 'Ask a question', 'கேள்வி கேளுங்கள்'), () => onTab(HomeTab.ask)),
      (Icons.event_available, tr('හොඳ වෙලාවක් හොයන්න', 'Find a good time', 'நல்ல நேரம் தேடுங்கள்'),
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MuhurtaScreen()))),
      (Icons.calendar_month_outlined, tr('ලබන අවුරුද්ද', 'The year ahead', 'வரும் ஆண்டு'), () => openResult(context, profile, tab: 4)),
      (Icons.back_hand_outlined, tr('අත් රේඛා බලමු', 'Read my palm', 'கைரேகை பார்ப்போம்'),
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PalmHomeScreen(profile: profile)))),
      (Icons.menu_book_outlined, tr('මගේ දින පොත', 'My day diary', 'என் நாட்குறிப்பு'), () => openDiary(context)),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.9,
      children: [
        for (final (icon, label, onTap) in items) _ActionTile(icon: icon, label: label, onTap: onTap),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: scheme.primary),
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

/// No "me" yet: add own details, or mark an earlier chart as mine.
class _AddMeCard extends StatelessWidget {
  const _AddMeCard({required this.others});
  final List<Profile> others;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('add_me'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(Icons.person_add_alt_1, size: 40, color: theme.colorScheme.primary),
          const SizedBox(height: 10),
          Text(tr('ඔයාගේ උපන් විස්තර එක පාරක් දාන්න', 'Add your birth details once', 'உங்கள் பிறப்பு விவரங்களை ஒரு முறை சேர்க்கவும்'),
              textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            tr('උපන් දිනය, වෙලාව සහ උපන් ගම විතරයි ඕනේ. එතකොට ඔයාගේ හඳහනත්, ඔයාටම ගැලපෙන අද දවසත් පෙන්වනවා. හැම දෙයක්ම තියෙන්නේ ඔයාගේ phone එකේ විතරයි.',
                'Only the date, time and place of birth. Then you see your chart and a day made for you. Everything stays on your phone.',
                'பிறந்த தேதி, நேரம், இடம் மட்டும் போதும். எல்லாம் உங்கள் தொலைபேசியில் மட்டுமே இருக்கும்.'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('add_me_button'),
            onPressed: () => openNewProfile(context, relation: Relation.self),
            icon: const Icon(Icons.add),
            label: Text(tr('මගේ විස්තර දාන්න', 'Add my details', 'என் விவரங்களைச் சேர்')),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(tr('කලින් දාපු හඳහනක් ඔයාගේ නම්, ඒක තෝරන්න:', 'Already saved yours? Pick it:', 'ஏற்கனவே சேமித்திருந்தால் தேர்ந்தெடுக்கவும்:'),
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in others.take(8))
                ActionChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text(p.name.isEmpty ? p.dateText : p.name),
                  onPressed: () => AppScope.of(context).save(p.withRelation(Relation.self)),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// "පවුල": everyone except me.
class _FamilyPage extends StatelessWidget {
  const _FamilyPage({required this.onOpenDay});
  final ValueChanged<String> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final theme = Theme.of(context);
    final items = familyProfiles(store.items);
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverToBoxAdapter(
          child: PageTitle(
            tr('පවුල', 'Family', 'குடும்பம்'),
            subtitle: tr('පවුලේ අයගේ සහ යාළුවන්ගේ හඳහන් මෙතන. 🔔 ලකුණ තියෙන අයගේ අද දවස ගැන හැමදාම උදේ පණිවිඩයක් එනවා.',
                'Charts of your family and friends. Those with 🔔 get a note about their day every morning.',
                'குடும்பத்தினர், நண்பர்களின் ஜாதகங்கள். 🔔 உள்ளவர்களுக்கு தினமும் காலை குறிப்பு வரும்.'),
          ),
        ),
      ),
      if (items.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(child: FamilyTodayCard(people: [?myProfile(store.items), ...items], onOpenDay: onOpenDay)),
        ),
      if (items.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.family_restroom, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.4)),
              const SizedBox(height: 16),
              Text(tr('තවම කවුරුත් නැහැ', 'Nobody yet', 'இன்னும் யாரும் இல்லை'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                tr('අම්මා, තාත්තා, දරුවෝ වගේ අයගේ උපන් විස්තර දාන්න. එයාලගේ අද දවසත්, පොරොන්දමුත් බලන්න පුළුවන්.',
                    'Add the birth details of your mother, father, children and others. You can see their day and check matching.',
                    'அம்மா, அப்பா, குழந்தைகள் போன்றோரின் பிறப்பு விவரங்களைச் சேர்க்கவும்.'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45),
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

/// Today, for the questions page.
ChatDay chatDayFor(Horoscope h) {
  final eph = SwephEphemeris();
  return ChatDay(h: h, today: DateTime.now(), pos: (t) => currentPositions(eph, t));
}

/// "ප්‍රශ්න අහන්න": ready-written answers from one person's chart.
class _AskPage extends StatefulWidget {
  const _AskPage();

  @override
  State<_AskPage> createState() => _AskPageState();
}

class _AskPageState extends State<_AskPage> {
  String? _id;
  final _sections = <String, List<PalapalaSection>>{};

  List<PalapalaSection> _sectionsOf(Profile p) => _sections[p.id] ??= () {
        final now = DateTime.now().toUtc();
        Map<Graha, double>? transits;
        try {
          transits = currentPositions(SwephEphemeris(), now);
        } catch (_) {}
        return buildPalapala(horoscopeOf(p), now: now, transits: transits);
      }();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = AppScope.of(context).items;
    final me = myProfile(all);
    final people = [?me, ...familyProfiles(all)];
    final p = people.where((x) => x.id == _id).firstOrNull ?? people.firstOrNull;
    final head = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageTitle(tr('ප්‍රශ්න අහන්න', 'Ask a question', 'கேள்வி கேளுங்கள்')),
        Container(
          key: const Key('ask_note'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 18, color: theme.colorScheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr(chatNote,
                    'These are short, ready-written answers based on the chart: guidance, not certainties. For big decisions, also talk to someone experienced.',
                    'இவை ஜாதகப்படி முன்பே எழுதப்பட்ட சிறு பதில்கள்: வழிகாட்டல் மட்டுமே. பெரிய முடிவுகளுக்கு அனுபவமுள்ளவரிடமும் கேளுங்கள்.'),
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ),
          ]),
        ),
        if (people.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final x in people)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(x.relation == Relation.self ? tr('මම', 'Me', 'நான்') : (x.name.isEmpty ? x.dateText : x.name)),
                    selected: x.id == p?.id,
                    onSelected: (_) => setState(() => _id = x.id),
                  ),
                ),
            ]),
          ),
        ],
      ]),
    );
    if (p == null) {
      return Column(children: [
        head,
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(tr('ප්‍රශ්න අහන්න කලින් ඔයාගේ උපන් විස්තර දාන්න.', 'Add your birth details first.', 'முதலில் உங்கள் பிறப்பு விவரங்களைச் சேர்க்கவும்.'),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => openNewProfile(context, relation: Relation.self),
                  child: Text(tr('මගේ විස්තර දාන්න', 'Add my details', 'என் விவரங்களைச் சேர்')),
                ),
              ]),
            ),
          ),
        ),
      ]);
    }
    return Column(children: [
      head,
      Expanded(
        child: AskTab(
          key: ValueKey('ask_${p.id}'),
          sections: _sectionsOf(p),
          name: p.name,
          beforeFirstAsk: () => ensureChartView(context, p.id, name: p.name),
          profileId: p.id,
          day: () => chatDayFor(horoscopeOf(p)),
          onMore: (g) => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ResultScreen(profile: p, horoscope: horoscopeOf(p), initialTab: 3, initialGroup: g),
          )),
        ),
      ),
    ]);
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
    final name = profile.name.isEmpty ? tr('නමක් නැහැ', 'No name', 'பெயர் இல்லை') : profile.name;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openResult(context, profile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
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
                Row(children: [
                  Flexible(child: Text(name, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                  if (profile.notify) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.notifications_active_outlined, size: 16, color: scheme.primary.withValues(alpha: 0.7)),
                  ],
                ]),
                const SizedBox(height: 2),
                Text(
                  [
                    if (profile.relation != null) profile.relation!.loc,
                    profile.dateText,
                    if (!profile.timeKnown) tr('වෙලාව දන්නේ නැහැ', 'time unknown', 'நேரம் தெரியாது'),
                  ].join('  ·  '),
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (h != null) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    if (h.lagnaRashi != null) InfoChip(tr('ලග්නය ${rashiL[h.lagnaRashi!]}', 'Lagna ${rashiL[h.lagnaRashi!]}', 'லக்னம் ${rashiL[h.lagnaRashi!]}')),
                    InfoChip(nakathL[h.janmaNakath]),
                  ]),
                ],
              ]),
            ),
            PopupMenuButton<String>(
              onSelected: (v) => v == 'edit' ? editProfile(context, profile) : _delete(context),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(tr('විස්තර වෙනස් කරන්න', 'Edit', 'திருத்து'))),
                PopupMenuItem(value: 'delete', child: Text(tr('අයින් කරන්න', 'Delete', 'நீக்கு'))),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final store = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('මේ හඳහන අයින් කරන්නද?', 'Delete this chart?', 'இந்த ஜாதகத்தை நீக்கவா?')),
        content: Text(tr('"${profile.name}" ගේ හඳහන මේ phone එකෙන් අයින් වෙනවා.', 'The chart of "${profile.name}" will be removed from this phone.', '"${profile.name}" ஜாதகம் இந்த தொலைபேசியிலிருந்து நீக்கப்படும்.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('එපා', 'Cancel', 'வேண்டாம்'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('අයින් කරන්න', 'Delete', 'நீக்கு'))),
        ],
      ),
    );
    if (ok == true) await store.delete(profile.id);
  }
}

/// Opens the form for a saved chart and saves the changes.
Future<void> editProfile(BuildContext context, Profile profile) async {
  final store = AppScope.of(context);
  final p = await Navigator.of(context).push<Profile>(
    MaterialPageRoute(builder: (_) => ProfileFormScreen(initial: profile)),
  );
  if (p != null) await store.save(p);
}

/// Small rounded label (lagna, nakath ...).
class InfoChip extends StatelessWidget {
  const InfoChip(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSecondaryContainer)),
    );
  }
}
