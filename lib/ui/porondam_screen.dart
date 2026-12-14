import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../data/profile.dart';
import '../engine/constants.dart';
import '../engine/navamsha.dart';
import '../engine/porondam.dart';
import 'app_scope.dart';
import 'home_screen.dart';
import 'theme.dart';
import '../i18n/lang.dart';
import '../i18n/plain.dart';
import '../palapala/remedies.dart';
import 'remedy_widgets.dart';
import '../share/share_card.dart';
import 'art_banner.dart';

/// Pick a bride and a groom from the saved profiles and match them.
class PorondamScreen extends StatefulWidget {
  const PorondamScreen({super.key});

  @override
  State<PorondamScreen> createState() => _PorondamScreenState();
}

class _PorondamScreenState extends State<PorondamScreen> {
  String? _brideId, _groomId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final theme = Theme.of(context);
    final items = store.items;
    Profile? find(String? id) => items.where((p) => p.id == id).firstOrNull;
    final bride = find(_brideId) ?? items.where((p) => p.gender == Gender.female).firstOrNull;
    final groom = find(_groomId) ?? items.where((p) => p.gender == Gender.male).firstOrNull;

    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 32), children: [
      const ArtBanner(AppArt.porondam, key: Key('porondam_banner'), height: 150, alignment: Alignment(0, -0.3)),
      const SizedBox(height: 14),
      Text(tr('පොරොන්දම් ගැලපීම', 'Horoscope matching', 'ஜாதகப் பொருத்தம்'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(tr('සුරැකි හඳහන් දෙකක් තෝරලා ලංකාවේ පාවිච්චි වන ක්‍රමයට පොරොන්දම් බලන්න.', 'Pick two saved charts and check porondam the way it is done in Sri Lanka.', 'சேமித்த இரண்டு ஜாதகங்களைத் தேர்ந்தெடுத்து இலங்கை முறைப்படி பொருத்தம் பாருங்கள்.'),
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 20),
      if (items.length < 2)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Icon(Icons.people_outline, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(tr('පොරොන්දම් බලන්න දෙන්නෙක්ගේ හඳහන් ඕනේ. "මගේ" සහ "පවුල" එකෙන් එකතු කරන්න.', 'You need 2 people\'s charts to match. Add them under "Me" and "Family".', 'பொருத்தம் பார்க்க 2 ஜாதகங்கள் தேவை. "நான்", "குடும்பம்" பகுதிகளில் சேர்க்கவும்.'),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => openNewProfile(context),
                icon: const Icon(Icons.add),
                label: Text(tr('අලුත් හඳහනක්', 'New chart', 'புதிய ஜாதகம்')),
              ),
            ]),
          ),
        )
      else ...[
        _PersonPicker(
          label: tr('මනාලිය', 'Bride', 'மணமகள்'),
          icon: Icons.female,
          value: bride,
          items: items,
          onChanged: (p) => setState(() => _brideId = p?.id),
        ),
        Center(
          child: IconButton.filledTonal(
            tooltip: tr('මාරු කරන්න', 'Swap', 'மாற்று'),
            onPressed: () => setState(() {
              final b = bride?.id;
              _brideId = groom?.id;
              _groomId = b;
            }),
            icon: const Icon(Icons.swap_vert),
          ),
        ),
        _PersonPicker(
          label: tr('මනාලයා', 'Groom', 'மணமகன்'),
          icon: Icons.male,
          value: groom,
          items: items,
          onChanged: (p) => setState(() => _groomId = p?.id),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          key: const Key('match'),
          onPressed: bride == null || groom == null || bride.id == groom.id
              ? null
              : () async {
                  await AdService.instance.maybeShowInterstitial();
                  if (!context.mounted) return;
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PorondamResultScreen(bride: bride, groom: groom),
                  ));
                },
          icon: const Icon(Icons.favorite),
          label: Text(tr('පොරොන්දම් බලන්න', 'Check matching', 'பொருத்தம் பார்')),
        ),
      ],
    ]);
  }
}

class _PersonPicker extends StatelessWidget {
  const _PersonPicker({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final IconData icon;
  final Profile? value;
  final List<Profile> items;
  final ValueChanged<Profile?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value?.id,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      items: [
        for (final p in items)
          DropdownMenuItem(value: p.id, child: Text('${p.name}  ·  ${p.dateText}', overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (id) => onChanged(items.where((p) => p.id == id).firstOrNull),
    );
  }
}

class PorondamResultScreen extends StatelessWidget {
  const PorondamResultScreen({super.key, required this.bride, required this.groom});
  final Profile bride, groom;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: CoinWallet.instance,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final unlockKey = porondamUnlockKey(bride, groom);
    final full = !rewardSource.supported || CoinWallet.instance.isUnlocked(unlockKey);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hb = horoscopeOf(bride), hg = horoscopeOf(groom);
    final r = matchPorondam(bride: hb, groom: hg);
    final verdict = switch (r.overall) {
      PorondamStatus.good => tr('හොඳ ගැලපීමක්', 'Good match', 'நல்ல பொருத்தம்'),
      PorondamStatus.average => tr('සාමාන්‍ය ගැලපීමක්', 'Average match', 'நடுத்தர பொருத்தம்'),
      PorondamStatus.bad => tr('ගැලපීම අඩුයි', 'Weak match', 'பொருத்தம் குறைவு'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(tr('පොරොන්දම්', 'Matching', 'பொருத்தம்')), actions: const [CoinChip()]),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: headerGradient(scheme), borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            Row(children: [
              Expanded(child: _Who(name: bride.name, nak: nakathL[hb.janmaNakath], rashi: rashiL[hb.of(Graha.chandra).rashi])),
              const Icon(Icons.favorite, color: brandGold, size: 32),
              Expanded(child: _Who(name: groom.name, nak: nakathL[hg.janmaNakath], rashi: rashiL[hg.of(Graha.chandra).rashi])),
            ]),
            const SizedBox(height: 18),
            Text(verdict, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Score(value: '${r.majorOk}/10', label: tr('දස පොරොන්දම්', '10 main porondam', '10 முக்கிய பொருத்தங்கள்')),
              const SizedBox(width: 28),
              _Score(value: '${r.score}/${r.items.length}', label: tr('ගැළපෙන පොරොන්දම්', 'Porondam that agree', 'பொருந்தும் பொருத்தங்கள்')),
            ]),
          ]),
        ),
        if (r.criticalFails.isNotEmpty)
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Icon(Icons.warning_amber, color: scheme.onErrorContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('${r.criticalFails.map((i) => i.name).join(', ')} ගැලපෙන්නේ නැහැ. මේවා වැදගත් නිසා තීරණයක් ගන්න කලින් අත්දැකීම් තියෙන ජ්‍යෝතිෂවේදියෙක්ගෙන් අහන්න.', '${r.criticalFails.map((i) => porondamNameL(i.key, i.name)).join(', ')} do not agree. These are important, so be sure to ask an astrologer.', '${r.criticalFails.map((i) => porondamNameL(i.key, i.name)).join(', ')} பொருந்தவில்லை. இவை முக்கியமானவை, ஜோதிடரிடம் கட்டாயம் கேளுங்கள்.'),
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ]),
            ),
          ),
        for (final i in r.criticalFails) RemedyBox(remedy: porondamRemedy(i.key)),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const Key('share_porondam'),
            icon: const Icon(Icons.share, size: 18),
            label: Text(tr('Share කරන්න', 'Share', 'பகிர்')),
            onPressed: () => shareCard(
              context,
              ShareCard(
                kicker: tr('පොරොන්දම්', 'Porondam', 'பொருத்தம்'),
                title: '${bride.name} ♥ ${groom.name}',
                body: verdict,
                lines: [
                  tr('දස පොරොන්දම්: ${r.majorOk}/10', '10 main porondam: ${r.majorOk}/10', '10 பொருத்தங்கள்: ${r.majorOk}/10'),
                  tr('ගැළපෙන පොරොන්දම්: ${r.score}/${r.items.length}', 'Porondam that agree: ${r.score}/${r.items.length}', 'பொருந்தியவை: ${r.score}/${r.items.length}'),
                ],
              ),
              fileName: 'porondam.png',
              text: tr('අපේ පොරොන්දම් බැලුවා.', 'We checked our porondam.', 'எங்கள் பொருத்தம் பார்த்தோம்.'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _SectionTitle(tr('දස පොරොන්දම්', '10 main porondam', '10 முக்கிய பொருத்தங்கள்')),
        for (final i in r.major) _ItemTile(item: i, showDetail: full),
        const SizedBox(height: 8),
        if (full) ...[
          _SectionTitle(tr('අමතර පොරොන්දම් සහ පාප', 'Other porondam and papa', 'கூடுதல் பொருத்தங்கள் மற்றும் பாபம்')),
          for (final i in r.extra) _ItemTile(item: i),
          _NavamshaTile(m: navamshaMatch(hb, hg)),
        ] else
          Card(
            key: const Key('porondam_locked'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const Icon(Icons.lock_outline, color: brandGold, size: 32),
                const SizedBox(height: 8),
                Text(
                  tr('අමතර පොරොන්දම් 10 (නාඩි, වෘක්ෂ, ආයුෂ, පක්ෂි, ලිංග ...), පාප ගැලපීම සහ හැම පොරොන්දමකම හේතුව බලන්න.', 'See the other 10 porondam (nadi, vruksha, ayush, pakshi, linga ...), the papa comparison and the reason for each one.', 'மேலும் 10 பொருத்தங்கள் (நாடி, விருட்சம், ஆயுள், பட்சி, லிங்கம் ...), பாப ஒப்பீடு மற்றும் ஒவ்வொன்றின் காரணத்தையும் பாருங்கள்.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('unlock_porondam'),
                  onPressed: () => ensureUnlocked(context,
                      key: unlockKey, cost: CoinRules.porondamCost, what: tr('සම්පූර්ණ පොරොන්දම් වාර්තාව', 'Full matching report', 'முழு பொருத்த அறிக்கை')),
                  icon: const Icon(Icons.lock_open),
                  label: Text(unlockLabel(CoinRules.porondamCost)),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          color: scheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              tr('සටහන: මේක phone එකෙන් කරපු ගණනයක්. පොරොන්දම් 20 ම බැලුවා, "සාමාන්‍යයි" ඒවාත් ගැලපෙනවා කියලා ගත්තා. මඟුලක් ගැන තීරණය කරන්න කලින් හඳහන් දෙකම ජ්‍යෝතිෂවේදියෙක්ට පෙන්වන්න.', 'Note: this is a computer calculation. All 20 porondam are checked and "average" counts as agreeing. Show both charts to an astrologer before deciding on a marriage.', 'குறிப்பு: இது கணினி கணக்கீடு. 20 பொருத்தங்களும் பார்க்கப்பட்டன; "நடுத்தரம்" பொருந்துவதாகக் கணக்கிடப்படுகிறது. திருமண முடிவுக்கு முன் இரு ஜாதகங்களையும் ஜோதிடரிடம் காட்டுங்கள்.'),
              style: const TextStyle(height: 1.5),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Unlock key for the full porondam report of one couple.
String porondamUnlockKey(Profile bride, Profile groom) => 'porondam:${bride.id}|${groom.id}';

/// Navamsha check: extra information, not counted in the 20.
class _NavamshaTile extends StatelessWidget {
  const _NavamshaTile({required this.m});
  final NavamshaMatch m;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = m.ok ? goodColor(scheme) : averageColor(scheme);
    return Card(
      key: const Key('navamsha_match'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(m.ok ? Icons.check_circle : Icons.remove_circle, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TermLabel(tr('නවාංශ ගැලපීම (අමතර තොරතුරක්, 20ට ගණන් නොකෙරේ)', 'Navamsha check (extra information, not counted in the 20)', 'நவாம்ச பொருத்தம் (கூடுதல் தகவல், 20-ல் கணக்கிடப்படாது)'), 'navamsha',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              for (final l in m.lines)
                Text(l, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Who extends StatelessWidget {
  const _Who({required this.name, required this.nak, required this.rashi});
  final String name, nak, rashi;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        Text('$nak · $rashi', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
      ]);
}

class _Score extends StatelessWidget {
  const _Score({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: const TextStyle(color: brandGold, fontSize: 22, fontWeight: FontWeight.w700)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
      ]);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, this.showDetail = true});
  final PorondamItem item;
  final bool showDetail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon, word) = switch (item.status) {
      PorondamStatus.good => (goodColor(scheme), Icons.check_circle, tr('හොඳයි', 'Good', 'நன்று')),
      PorondamStatus.average => (averageColor(scheme), Icons.remove_circle, tr('සාමාන්‍යයි', 'Average', 'நடுத்தரம்')),
      PorondamStatus.bad => (badColor(scheme), Icons.cancel, tr('ගැලපෙන්නේ නැහැ', 'Does not agree', 'பொருந்தாது')),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(porondamNameL(item.key, item.name), style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(word, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
              if (showDetail) ...[
                const SizedBox(height: 4),
                Text(item.detail, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
