import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_scope.dart';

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
      Text('සැකසුම්', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: const Text('Backup (export)'),
            subtitle: const Text('හඳහන් සියල්ල JSON ලෙස copy කරන්න'),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: store.exportJson()));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('හඳහන් ${store.items.length} ක් copy කළා. ආරක්ෂිත තැනක paste කරන්න.')),
                );
              }
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Restore (import)'),
            subtitle: const Text('කලින් copy කළ JSON එක paste කරන්න'),
            onTap: () => _import(context),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Card(
        child: Column(children: [
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('පෞද්ගලිකත්වය'),
            subtitle: Text('උපන් විස්තර මෙම දුරකථනයේ පමණක් සුරැකේ. කිසිම සේවාදායකයකට යවන්නේ නැත.'),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.calculate_outlined),
            title: Text('ගණනය කිරීම'),
            subtitle: Text('Swiss Ephemeris (Moshier), ලාහිරි අයනාංශය, මධ්‍යම රාහු, විංශෝත්තරී දශා.'),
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
            subtitle: const Text('Swiss Ephemeris © Astrodienst AG (AGPL). ස්ථාන දත්ත: GeoNames (CC BY 4.0).'),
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
          decoration: const InputDecoration(hintText: 'JSON එක මෙතන paste කරන්න'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('එපා')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Import')),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final n = await store.importJson(raw);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('අලුත් හඳහන් $n ක් එකතු කළා.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('JSON එක කියවන්න බැහැ.')));
      }
    }
  }
}
