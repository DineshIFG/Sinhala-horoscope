/// හස්ත රේඛා: learn-the-lines guide, the "මගේ අත බලමු" self-check, and the
/// result (short lines free; full report + hand-and-lagna cards for coins).
/// No camera and no AI: the user looks at their own hand and picks the
/// drawing that is closest.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../data/profile.dart';
import '../engine/horoscope.dart';
import '../i18n/lang.dart';
import '../palapala/daily.dart' show dayNumber;
import '../palm/palm_data.dart';
import '../palm/palm_reading.dart';
import '../share/share_card.dart';
import 'home_screen.dart' show horoscopeOf;
import 'palm_sketch.dart';

String get _title => tr('අත් රේඛා', 'Palm reading', 'கைரேகை');

Horoscope? _chartOf(Profile p, Horoscope? given) {
  if (given != null) return given;
  try {
    return horoscopeOf(p);
  } catch (_) {
    return null;
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Card(
      key: const Key('palm_disclaimer'),
      color: s.secondaryContainer.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, size: 18, color: s.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(palmDisclaimer, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45))),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------ home

class PalmHomeScreen extends StatefulWidget {
  const PalmHomeScreen({super.key, required this.profile, this.horoscope});
  final Profile profile;

  /// Defaults to the profile's chart.
  final Horoscope? horoscope;

  @override
  State<PalmHomeScreen> createState() => _PalmHomeScreenState();
}

class _PalmHomeScreenState extends State<PalmHomeScreen> {
  PalmAnswers? _answers;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final a = await PalmStore.load(widget.profile.id);
    if (mounted) setState(() => (_answers = a, _loaded = true));
  }

  Future<void> _startQuiz({bool fresh = false}) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PalmQuizScreen(profile: widget.profile, horoscope: widget.horoscope, start: fresh ? null : _answers)));
    _load();
  }

  void _openResult() => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PalmResultScreen(profile: widget.profile, answers: _answers!, horoscope: widget.horoscope)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = _answers?.complete ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/art/palm_reading.webp',
                        key: const Key('palm_home_art'),
                        width: 110,
                        height: 138,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const PalmSketch(PalmDraw(focus: PalmFocus.all, showFate: true), size: 120),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('මගේ අත බලමු', 'Read my palm', 'என் கையைப் பார்ப்போம்'),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                          tr('ඔයාගේ අත බලලා, පින්තූර වලින් ළඟම එක තෝරන්න. ප්‍රශ්න ${palmQuestions.length}යි, විනාඩි 3ක් විතර යනවා.',
                              'Look at your hand and pick the closest drawing. ${palmQuestions.length} questions, about 3 minutes.',
                              'உங்கள் கையைப் பார்த்து அருகிலுள்ள படத்தைத் தேர்வுசெய்யுங்கள். ${palmQuestions.length} கேள்விகள், சுமார் 3 நிமிடம்.'),
                          style: theme.textTheme.bodySmall?.copyWith(height: 1.45, color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        if (done) ...[
                          FilledButton(
                              key: const Key('palm_see_result'),
                              onPressed: _openResult,
                              child: Text(tr('මගේ ප්‍රතිඵලය බලන්න', 'See my result', 'என் முடிவைப் பார்'))),
                          TextButton(
                              key: const Key('palm_redo'),
                              onPressed: () => _startQuiz(fresh: true),
                              child: Text(tr('ආයෙ මුල ඉඳන් කරන්න', 'Start again', 'மீண்டும் தொடங்கு'))),
                        ] else
                          FilledButton(
                            key: const Key('palm_start'),
                            onPressed: _startQuiz,
                            child: Text(_answers == null
                                ? tr('පටන් ගමු', 'Start', 'தொடங்குவோம்')
                                : tr('ඉතිරි ටික කරමු', 'Continue', 'தொடரவும்')),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 4),
              const _Disclaimer(),
              const SizedBox(height: 16),
              Text(tr('අත් රේඛා ඉගෙන ගමු', 'Learn the lines', 'ரேகைகளைக் கற்போம்'),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (var i = 0; i < palmGuide.length; i++)
                Card(
                  child: ListTile(
                    key: Key('palm_guide_$i'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: PalmGuideArt(palmGuide[i], size: 52, thumb: true),
                    title: Text(palmGuide[i].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PalmGuideScreen(start: i))),
                  ),
                ),
            ]),
    );
  }
}

// ------------------------------------------------------------ guide

class PalmGuideScreen extends StatefulWidget {
  const PalmGuideScreen({super.key, this.start = 0});
  final int start;

  @override
  State<PalmGuideScreen> createState() => _PalmGuideScreenState();
}

class _PalmGuideScreenState extends State<PalmGuideScreen> {
  late final _pages = PageController(initialPage: widget.start);
  late int _i = widget.start;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _i == palmGuide.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('${_i + 1} / ${palmGuide.length}')),
      body: Column(children: [
        Expanded(
          child: PageView.builder(
            controller: _pages,
            itemCount: palmGuide.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (context, i) {
              final g = palmGuide[i];
              return ListView(padding: const EdgeInsets.all(20), children: [
                Center(child: PalmGuideArt(g, size: 260)),
                const SizedBox(height: 20),
                Text(g.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Text(g.body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6)),
              ]);
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(children: [
              if (_i > 0)
                TextButton(
                  onPressed: () => _pages.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                  child: Text(tr('කලින්', 'Back', 'முந்தைய')),
                ),
              const Spacer(),
              FilledButton(
                key: const Key('palm_guide_next'),
                onPressed: last
                    ? () => Navigator.of(context).pop()
                    : () => _pages.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                child: Text(last ? tr('හරි', 'Done', 'சரி') : tr('ඊළඟ', 'Next', 'அடுத்து')),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// "අද ඉගෙන ගන්න": one page of the guide a day. Sinhala only, like the guide.
class PalmLessonCard extends StatelessWidget {
  const PalmLessonCard({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    if (lang != Lang.si) return const SizedBox.shrink();
    final i = dayNumber(day) % palmGuide.length;
    final g = palmGuide[i];
    final theme = Theme.of(context);
    return Card(
      key: const Key('palm_lesson'),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
        leading: PalmGuideArt(g, size: 52, thumb: true),
        title: Text('අද ඉගෙන ගන්න: ${g.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(g.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(height: 1.45)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PalmGuideScreen(start: i))),
      ),
    );
  }
}

/// The picture for a guide page: the illustration(s) when the card has any,
/// otherwise the drawn sketch. [thumb] shows only the first picture, for list
/// rows.
class PalmGuideArt extends StatelessWidget {
  const PalmGuideArt(this.card, {super.key, this.size = 220, this.thumb = false});
  final PalmGuideCard card;
  final double size;
  final bool thumb;

  @override
  Widget build(BuildContext context) {
    final imgs = thumb ? card.images.take(1).toList() : card.images;
    if (imgs.isEmpty) return PalmSketch(card.draw, size: size);
    Widget one(String path, double side) => ClipRRect(
          borderRadius: BorderRadius.circular(thumb ? 8 : 16),
          child: Image.asset(
            path,
            width: side,
            height: side,
            fit: BoxFit.cover,
            semanticLabel: card.title,
            errorBuilder: (_, _, _) => PalmSketch(card.draw, size: side),
          ),
        );
    if (imgs.length == 1) return one(imgs.first, size);
    // Two or more: side by side, each a little smaller so they fit a phone.
    final side = size * 0.62;
    return Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
      for (final p in imgs) one(p, side),
    ]);
  }
}

// ------------------------------------------------------------ quiz

class PalmQuizScreen extends StatefulWidget {
  const PalmQuizScreen({super.key, required this.profile, this.horoscope, this.start});
  final Profile profile;
  final Horoscope? horoscope;

  /// Earlier answers to continue from.
  final PalmAnswers? start;

  @override
  State<PalmQuizScreen> createState() => _PalmQuizScreenState();
}

class _PalmQuizScreenState extends State<PalmQuizScreen> {
  late PalmAnswers _a = widget.start ?? const PalmAnswers();

  /// 0 = which hand, then one page per question.
  late int _page = widget.start == null
      ? 0
      : 1 + palmQuestions.indexWhere((q) => !widget.start!.answers.containsKey(q.id)).clamp(0, palmQuestions.length - 1);

  int get _pageCount => palmQuestions.length + 1;

  Future<void> _pick(String questionId, String option) async {
    setState(() => _a = _a.withAnswer(questionId, option));
    await PalmStore.save(widget.profile.id, _a);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _next();
  }

  void _next() {
    if (_page < _pageCount - 1) {
      setState(() => _page++);
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => PalmResultScreen(profile: widget.profile, answers: _a, horoscope: widget.horoscope)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _page--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: (_page + 1) / _pageCount),
          ),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey(_page), child: _page == 0 ? _handPage(context) : _questionPage(context, palmQuestions[_page - 1])),
        ),
      ),
    );
  }

  Widget _handPage(BuildContext context) {
    final theme = Theme.of(context);
    Widget choice(PalmHand h, String label, String note) => Card(
          child: ListTile(
            key: Key('palm_hand_${h.name}'),
            title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(note),
            trailing: Icon(_a.hand == h ? Icons.radio_button_checked : Icons.radio_button_off, color: theme.colorScheme.primary),
            onTap: () async {
              setState(() => _a = _a.withHand(h));
              await PalmStore.save(widget.profile.id, _a);
              if (mounted) _next();
            },
          ),
        );
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(tr('කුමන අතද බලන්නේ?', 'Which hand will you look at?', 'எந்தக் கையைப் பார்ப்பீர்கள்?'),
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(
          tr('ඔයා ලියන අත තෝරන්න. හොඳ එළියක් තියෙන තැනක, අත්ල ටිකක් නවලා බලන්න.',
              'Pick the hand you write with. Look in good light with the palm slightly cupped.',
              'நீங்கள் எழுதும் கையைத் தேர்வுசெய்யுங்கள். நல்ல வெளிச்சத்தில் பாருங்கள்.'),
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
      const SizedBox(height: 16),
      choice(PalmHand.right, tr('දකුණු අත', 'Right hand', 'வலது கை'), tr('ගොඩක් අය ලියන්නේ මේ අතෙන්', 'Most people write with this one', 'பெரும்பாலானோர் இதில் எழுதுவர்')),
      choice(PalmHand.left, tr('වම් අත', 'Left hand', 'இடது கை'), tr('වමතින් ලියනවා නම්', 'If you are left-handed', 'இடது கைப் பழக்கம் என்றால்')),
      const SizedBox(height: 8),
      Text(tr('පින්තූර වල තියෙන්නේ දකුණු අත. වම් අත නම් කණ්ණාඩියෙන් වගේ හිතන්න.', 'Drawings show a right hand; for the left, think of a mirror image.', 'படங்கள் வலது கை; இடது கைக்கு கண்ணாடிப் பிம்பமாக நினையுங்கள்.'),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    ]);
  }

  Widget _questionPage(BuildContext context, PalmQuestion q) {
    final theme = Theme.of(context);
    final picked = _a.answers[q.id];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      Text('$_page / ${palmQuestions.length} · ${q.part}', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
      const SizedBox(height: 6),
      Text(q.ask, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.4)),
      const SizedBox(height: 14),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.78,
        children: [
          for (final o in q.options)
            _OptionCard(
              key: Key('palm_opt_${q.id}_${o.id}'),
              option: o,
              image: palmOptionImage(q.id, o.id),
              selected: picked == o.id,
              onTap: () => _pick(q.id, o.id),
            ),
        ],
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        key: Key('palm_unsure_${q.id}'),
        onPressed: () => _pick(q.id, palmUnsure),
        child: Text(palmUnsureLabel),
      ),
    ]);
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({super.key, required this.option, required this.selected, required this.onTap, this.image});
  final PalmOption option;
  final String? image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? s.primary : Colors.transparent, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            Expanded(child: PalmOptionArt(option, image: image, size: 120)),
            const SizedBox(height: 6),
            Text(option.label,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, height: 1.3)),
          ]),
        ),
      ),
    );
  }
}

/// An answer's picture when it has one, otherwise its drawn sketch.
class PalmOptionArt extends StatelessWidget {
  const PalmOptionArt(this.option, {super.key, this.image, this.size = 120});
  final PalmOption option;
  final String? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final sketch = FittedBox(child: PalmSketch(option.draw, size: size));
    final img = image;
    if (img == null) return sketch;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size < 60 ? 8 : 12),
      child: Image.asset(
        img,
        width: size < 60 ? size : null,
        height: size < 60 ? size : null,
        fit: BoxFit.contain,
        semanticLabel: option.label,
        errorBuilder: (_, _, _) => sketch,
      ),
    );
  }
}

// ------------------------------------------------------------ result

/// The person's hand drawn from their answers.
PalmDraw palmDrawOf(PalmAnswers a) {
  String? pick(String q) {
    final v = a.answers[q];
    return v == palmUnsure ? null : v;
  }

  final shape = pick('shape');
  final fingers = pick('fingers');
  final thumb = pick('thumb');
  return PalmDraw(
    focus: PalmFocus.all,
    longPalm: shape == 'fire' || shape == 'water',
    longFingers: shape == 'air' || shape == 'water',
    life: pick('life'),
    head: pick('head'),
    heart: pick('heart'),
    fate: pick('fate'),
    mount: pick('mount'),
    ringLonger: fingers == 'ring' ? true : (fingers == 'index' ? false : null),
    thumbFlexible: thumb == null ? null : thumb == 'flexible',
  );
}

class PalmResultScreen extends StatelessWidget {
  const PalmResultScreen({super.key, required this.profile, required this.answers, this.horoscope});
  final Profile profile;
  final PalmAnswers answers;
  final Horoscope? horoscope;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chosen = answers.chosen;
    final key = palmUnlockKey(profile.id);
    final hand = answers.hand == PalmHand.right ? tr('දකුණු අත', 'Right hand', 'வலது கை') : tr('වම් අත', 'Left hand', 'இடது கை');
    final shape = answers.chosen.where((x) => x.$1.id == 'shape').map((x) => x.$2).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(tr('මගේ අත', 'My palm', 'என் கை')), actions: [
        if (chosen.isNotEmpty)
          Builder(
            builder: (context) => IconButton(
              key: const Key('share_palm'),
              tooltip: tr('Share කරන්න', 'Share', 'பகிர்'),
              icon: const Icon(Icons.share),
              onPressed: () => shareCard(
                context,
                ShareCard(
                  kicker: _title,
                  title: tr('මගේ අත කියන දේ', 'What my palm says', 'என் கை சொல்வது'),
                  body: shape?.short ?? chosen.first.$2.short,
                  lines: [for (final (q, o) in chosen.where((x) => x.$1.id != 'shape').take(3)) '${q.part}: ${o.short}'],
                ),
                fileName: 'my-palm.png',
                text: tr('මගේ අත් රේඛා', 'My palm reading', 'என் கைரேகை'),
              ),
            ),
          ),
      ]),
      bottomNavigationBar: const AdBanner(safeBottom: true),
      body: ListenableBuilder(
        listenable: CoinWallet.instance,
        builder: (context, _) {
          final open = !rewardSource.supported || CoinWallet.instance.isUnlocked(key);
          final h = open ? _chartOf(profile, horoscope) : null;
          final links = h == null ? const <PalmLagnaCard>[] : palmLagnaCards(answers, h);
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  PalmSketch(palmDrawOf(answers), size: 130),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(profile.name.isEmpty ? hand : '${profile.name} · $hand',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(shape?.short ?? tr('ඔයාගේ අත', 'Your palm', 'உங்கள் கை'),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.4)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Text(tr('කෙටියෙන්', 'In short', 'சுருக்கமாக'), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (chosen.isEmpty)
              Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(tr('උත්තර මදි. ආයෙ උත්සාහ කරන්න.', 'Not enough answers. Try again.', 'பதில்கள் போதவில்லை. மீண்டும் முயலுங்கள்.')))),
            for (final (q, o) in chosen)
              Card(
                child: ListTile(
                  leading: PalmOptionArt(o, image: palmOptionImage(q.id, o.id), size: 44),
                  title: Text(q.part, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                  subtitle: Text(o.short, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                ),
              ),
            const SizedBox(height: 12),
            if (!open && chosen.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Icon(Icons.lock_outline, color: theme.colorScheme.secondary, size: 32),
                    const SizedBox(height: 8),
                    Text(
                        tr('සම්පූර්ණ වාර්තාව: හැම රේඛාවක් ගැනම විස්තරයක් සහ ඔයාගේ අත ඔයාගේ හඳහනත් එක්ක සසඳලා.',
                            'Full report: each line explained, and your palm compared with your horoscope.',
                            'முழு அறிக்கை: ஒவ்வொரு ரேகையின் விளக்கம், உங்கள் ஜாதகத்துடன் ஒப்பீடு.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('unlock_palm'),
                      onPressed: () => ensureUnlocked(context,
                          key: key, cost: CoinRules.palmReportCost, what: tr('අත් රේඛා සම්පූර්ණ වාර්තාව', 'Full palm report', 'முழு கைரேகை அறிக்கை')),
                      icon: const Icon(Icons.lock_open),
                      label: Text(unlockLabel(CoinRules.palmReportCost)),
                    ),
                  ]),
                ),
              ),
            if (open && chosen.isNotEmpty) ...[
              Text(tr('සම්පූර්ණ වාර්තාව', 'Full report', 'முழு அறிக்கை'),
                  key: const Key('palm_full'), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final (q, o) in chosen)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(q.part, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(o.full, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6)),
                    ]),
                  ),
                ),
              if (links.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(tr('ඔයාගේ අතයි, ඔයාගේ හඳහනයි', 'Your palm and your horoscope', 'உங்கள் கையும் ஜாதகமும்'),
                    key: const Key('palm_lagna'), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                for (final c in links)
                  Card(
                    child: ListTile(
                      leading: Icon(
                          switch (c.link) {
                            PalmLink.agrees => Icons.auto_awesome,
                            PalmLink.grows => Icons.trending_up,
                            PalmLink.neutral => Icons.balance,
                          },
                          color: theme.colorScheme.primary),
                      title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(c.text, style: const TextStyle(height: 1.5)),
                    ),
                  ),
              ],
            ],
            const SizedBox(height: 12),
            const _Disclaimer(),
          ]);
        },
      ),
    );
  }
}
