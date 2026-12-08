import 'package:flutter/material.dart';

import '../palapala/remedies.dart';
import '../i18n/lang.dart';
import 'theme.dart';

/// "Piliyam" box: day, what to do, and what to be careful about.
class RemedyBox extends StatelessWidget {
  const RemedyBox({super.key, required this.remedy, this.initiallyExpanded = false});
  final Remedy remedy;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: goodColor(scheme).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: const Key('remedy'),
            initiallyExpanded: initiallyExpanded,
            dense: true,
            leading: Icon(Icons.spa_outlined, color: goodColor(scheme)),
            title: Text(tr('පිළියම්', 'Remedies', 'பரிகாரங்கள்'), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(remedy.title, style: small),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${tr('හොඳම දවස', 'Best day', 'சிறந்த நாள்')}: ${remedy.day}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              for (final s in remedy.steps)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(s, style: const TextStyle(height: 1.5))),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(remedy.care, style: small),
            ],
          ),
        ),
      ),
    );
  }
}
