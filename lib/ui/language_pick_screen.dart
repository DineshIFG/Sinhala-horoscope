/// First-launch screen: the user picks Sinhala, English or Tamil before
/// anything else. Shown once; the language can be changed later in Settings.
library;

import 'package:flutter/material.dart';

import '../i18n/lang.dart';
import 'look.dart';

class LanguagePickScreen extends StatefulWidget {
  const LanguagePickScreen({super.key, this.initial, this.onChosen});

  /// Language selected when the screen opens (default: the phone's language).
  final Lang? initial;

  /// Called after the choice is saved (starts ads and notifications).
  final VoidCallback? onChosen;

  @override
  State<LanguagePickScreen> createState() => _LanguagePickScreenState();
}

/// Words on this screen, each in its own language.
const Map<Lang, (String, String, String)> _words = {
  // title, hint, continue
  Lang.si: ('භාෂාව තෝරන්න', 'පස්සේ සැකසුම් වලින් වෙනස් කරන්න පුළුවන්', 'ඉදිරියට'),
  Lang.en: ('Choose your language', 'You can change it later in Settings', 'Continue'),
  Lang.ta: ('மொழியைத் தேர்ந்தெடுக்கவும்', 'பின்னர் அமைப்புகளில் மாற்றலாம்', 'தொடரவும்'),
};

const Map<Lang, String> _sample = {
  Lang.si: 'අද දවසේ පලාපල, හඳහන, පොරොන්දම්',
  Lang.en: 'Daily forecast, horoscope, matching',
  Lang.ta: 'இன்றைய பலன், ஜாதகம், பொருத்தம்',
};

class _LanguagePickScreenState extends State<LanguagePickScreen> {
  late Lang _sel = widget.initial ?? LangController.deviceLang();
  bool _saving = false;

  Future<void> _continue() async {
    if (_saving) return;
    setState(() => _saving = true);
    await LangController.instance.choose(_sel);
    widget.onChosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pal = AppLook.instance.palette;
    final w = _words[_sel]!;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [pal.top, pal.bottom],
          ),
        ),
        child: SafeArea(
          // Scrolls only on very small screens or with large text.
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.translate, size: 48, color: Colors.white),
                const SizedBox(height: 16),
                // All three titles, so everyone can read at least one.
                for (final l in Lang.values)
                  Text(
                    _words[l]!.$1,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: l == _sel ? 1 : 0.7),
                      fontWeight: l == _sel ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                const Spacer(),
                for (final l in Lang.values) ...[
                  _LangButton(
                    key: Key('lang-${l.name}'),
                    lang: l,
                    selected: l == _sel,
                    onTap: _saving ? null : () => setState(() => _sel = l),
                  ),
                  const SizedBox(height: 14),
                ],
                const Spacer(),
                Text(
                  w.$2,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('lang-continue'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: pal.bottom,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  onPressed: _saving ? null : _continue,
                  child: Text(w.$3),
                ),
              ],
            ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({super.key, required this.lang, required this.selected, required this.onTap});

  final Lang lang;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pal = AppLook.instance.palette;
    final fg = selected ? pal.bottom : Colors.white;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? Colors.white : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: selected ? 1 : 0.4), width: 1.5),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(lang.label,
                      style: theme.textTheme.headlineSmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(_sample[lang]!,
                      style: theme.textTheme.bodySmall?.copyWith(color: fg.withValues(alpha: 0.8))),
                ]),
              ),
              Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: fg, size: 28),
            ]),
          ),
        ),
      ),
    );
  }
}
