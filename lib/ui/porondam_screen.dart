import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../data/profile.dart';
import '../engine/constants.dart';
import '../engine/porondam.dart';
import 'app_scope.dart';
import 'home_screen.dart';
import 'theme.dart';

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
      Text('පොරොන්දම් ගැලපීම', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text('සුරැකි හඳහන් දෙකක් තෝරලා ලංකාවේ පාවිච්චි වන ක්‍රමයට පොරොන්දම් බලන්න.',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 20),
      if (items.length < 2)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Icon(Icons.people_outline, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              const Text('පොරොන්දම් බලන්න හඳහන් 2ක් ඕනෑ. "හඳහන්" පිටුවෙන් එකතු කරන්න.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => openNewProfile(context),
                icon: const Icon(Icons.add),
                label: const Text('අලුත් හඳහනක්'),
              ),
            ]),
          ),
        )
      else ...[
        _PersonPicker(
          label: 'මනාලිය',
          icon: Icons.female,
          value: bride,
          items: items,
          onChanged: (p) => setState(() => _brideId = p?.id),
        ),
        Center(
          child: IconButton.filledTonal(
            tooltip: 'මාරු කරන්න',
            onPressed: () => setState(() {
              final b = bride?.id;
              _brideId = groom?.id;
              _groomId = b;
            }),
            icon: const Icon(Icons.swap_vert),
          ),
        ),
        _PersonPicker(
          label: 'මනාලයා',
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
          label: const Text('පොරොන්දම් බලන්න'),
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hb = horoscopeOf(bride), hg = horoscopeOf(groom);
    final r = matchPorondam(bride: hb, groom: hg);
    final verdict = switch (r.overall) {
      PorondamStatus.good => 'හොඳ ගැලපීමක්',
      PorondamStatus.average => 'මධ්‍යම ගැලපීමක්',
      PorondamStatus.bad => 'ගැලපීම දුර්වලයි',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('පොරොන්දම්')),
      bottomNavigationBar: const AdBanner(),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: headerGradient(scheme), borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            Row(children: [
              Expanded(child: _Who(name: bride.name, nak: nakathSi[hb.janmaNakath], rashi: rashiSi[hb.of(Graha.chandra).rashi])),
              const Icon(Icons.favorite, color: brandGold, size: 32),
              Expanded(child: _Who(name: groom.name, nak: nakathSi[hg.janmaNakath], rashi: rashiSi[hg.of(Graha.chandra).rashi])),
            ]),
            const SizedBox(height: 18),
            Text(verdict, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Score(value: '${r.majorOk}/10', label: 'දස පොරොන්දම්'),
              const SizedBox(width: 28),
              _Score(value: '${r.goodCount}/${r.items.length}', label: 'හොඳ පොරොන්දම්'),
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
                    '${r.criticalFails.map((i) => i.name).join(', ')} නොගැලපේ. '
                    'මේවා වැදගත් නිසා ජ්‍යෝතිෂවේදියෙකුගෙන් අනිවාර්යයෙන් අහන්න.',
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        _SectionTitle('දස පොරොන්දම්'),
        for (final i in r.major) _ItemTile(item: i),
        const SizedBox(height: 8),
        _SectionTitle('අමතර පොරොන්දම් සහ පාප'),
        for (final i in r.extra) _ItemTile(item: i),
        const SizedBox(height: 12),
        Card(
          color: scheme.surfaceContainerHighest,
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'සටහන: මෙය පරිගණක ගණනයකි. වෘක්ෂ, ආයුෂ, පක්ෂි, භූත සහ ලිංග පොරොන්දම් තවම ඇතුළත් කර නැත. '
              'විවාහයක් ගැන තීරණයකට පෙර හඳහන් දෙකම ජ්‍යෝතිෂවේදියෙකුට පෙන්වන්න.',
              style: TextStyle(height: 1.5),
            ),
          ),
        ),
      ]),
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
        Text(value, style: const TextStyle(color: brandGold, fontSize: 26, fontWeight: FontWeight.w700)),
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
  const _ItemTile({required this.item});
  final PorondamItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon, word) = switch (item.status) {
      PorondamStatus.good => (goodColor(scheme), Icons.check_circle, 'හොඳයි'),
      PorondamStatus.average => (averageColor(scheme), Icons.remove_circle, 'මධ්‍යම'),
      PorondamStatus.bad => (badColor(scheme), Icons.cancel, 'නොගැලපේ'),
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
                Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(word, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
              const SizedBox(height: 4),
              Text(item.detail, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
            ]),
          ),
        ]),
      ),
    );
  }
}
