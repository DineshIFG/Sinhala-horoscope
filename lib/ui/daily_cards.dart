/// Small cards on the "අද" page that give a reason to come back: the
/// streak, the four parts of the day, and more.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../i18n/lang.dart';
import '../notify/notify_service.dart';
import '../notify/reschedule.dart';
import '../palapala/daily.dart';
import '../widget/home_widget_sync.dart';
import 'app_scope.dart';
import 'theme.dart';

/// "අද තෑග්ග": days in a row, today's coins and what tomorrow brings.
class DailyGiftCard extends StatelessWidget {
  const DailyGiftCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wallet = CoinWallet.instance;
    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) {
        if (wallet.streak == 0) return const SizedBox.shrink(); // wallet not loaded
        final today = CoinRules.dailyBonus + (wallet.streak % CoinRules.streakDays == 0 ? CoinRules.streakBonus : 0);
        return Card(
          key: const Key('daily_gift'),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => showCoinSheet(context),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Icon(Icons.card_giftcard, color: brandGold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tr('අද තෑග්ග', 'Today\'s gift', 'இன்றைய பரிசு'),
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text(tr('කාසි +$today', '+$today coins', '+$today நாணயங்கள்'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                StreakRow(wallet: wallet),
                const SizedBox(height: 4),
                Text(
                  tr('හෙටත් ආවොත් කාසි ${wallet.tomorrowCoins} ක් ලැබෙනවා.', 'Come back tomorrow for ${wallet.tomorrowCoins} coins.',
                      'நாளை வந்தால் ${wallet.tomorrowCoins} நாணயங்கள் கிடைக்கும்.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}

const Map<DayArea, IconData> _areaIcons = {
  DayArea.work: Icons.work_outline,
  DayArea.money: Icons.payments_outlined,
  DayArea.love: Icons.favorite_border,
  DayArea.health: Icons.spa_outlined,
};

/// Work, money, love and health for today, each with stars and one line.
class DayAreasCard extends StatelessWidget {
  const DayAreasCard({super.key, required this.areas});
  final List<AreaReading> areas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(children: [
          for (final a in areas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(_areaIcons[a.area], size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(a.area.loc, style: const TextStyle(fontWeight: FontWeight.w700))),
                      StarRow(a.stars),
                    ]),
                    Text(a.text, style: theme.textTheme.bodySmall?.copyWith(height: 1.45)),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
    );
  }
}

/// Five gold stars, [n] of them filled.
class StarRow extends StatelessWidget {
  const StarRow(this.n, {super.key});
  final int n;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++) Icon(i <= n ? Icons.star : Icons.star_border, color: brandGold, size: 16),
      ]);
}

/// Asks one thing at a time, after a couple of days of use: first the
/// evening message about tomorrow, then the home screen widget. Each is
/// asked once.
class DailyPromptCard extends StatefulWidget {
  const DailyPromptCard({super.key});

  @override
  State<DailyPromptCard> createState() => _DailyPromptCardState();
}

class _DailyPromptCardState extends State<DailyPromptCard> {
  static const _kWidgetAsked = 'widget_asked';
  bool _offerWidget = false;

  @override
  void initState() {
    super.initState();
    _checkWidget();
  }

  Future<void> _checkWidget() async {
    if (CoinWallet.instance.daysUsed < 3 || !await canAddHomeWidget()) return;
    final asked = (await SharedPreferences.getInstance()).getBool(_kWidgetAsked) ?? false;
    if (mounted && !asked) setState(() => _offerWidget = true);
  }

  Future<void> _widgetAnswered() async {
    setState(() => _offerWidget = false);
    await (await SharedPreferences.getInstance()).setBool(_kWidgetAsked, true);
  }

  @override
  Widget build(BuildContext context) {
    final n = NotifyService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([n, CoinWallet.instance]),
      builder: (context, _) {
        if (!n.supported) return const SizedBox.shrink();
        if (n.evening == null && CoinWallet.instance.daysUsed >= 2) {
          final store = AppScope.of(context);
          return PromptCard(
            key: const Key('ask_evening'),
            icon: Icons.nightlight_outlined,
            text: tr('හෙට දවස කොහොමද කියලා හැමදාම හවස 7.30 ට කියන්නද?', 'Shall we tell you about tomorrow every evening at 7.30?',
                'தினமும் மாலை 7.30க்கு நாளைய நாளைப் பற்றிச் சொல்லவா?'),
            yes: tr('ඔව්, කියන්න', 'Yes, please', 'ஆம்'),
            onYes: () async {
              await n.update(evening: true);
              await rescheduleNotifications(store);
            },
            onNo: () => n.update(evening: false),
          );
        }
        if (_offerWidget) {
          return PromptCard(
            key: const Key('ask_widget'),
            icon: Icons.widgets_outlined,
            text: tr('App එක open නොකරම අද දවස phone එකේ මුල් තිරයේ බලන්න පුළුවන්. ඒක දාන්නද?',
                'You can see your day on the phone\'s home screen without opening the app. Add it?',
                'App-ஐத் திறக்காமலேயே இன்றைய நாளை முகப்புத் திரையில் பார்க்கலாம். சேர்க்கவா?'),
            yes: tr('දාන්න', 'Add it', 'சேர்'),
            onYes: () {
              _widgetAnswered();
              addHomeWidget();
            },
            onNo: _widgetAnswered,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

/// A question with a yes button and "not now".
class PromptCard extends StatelessWidget {
  const PromptCard({super.key, required this.icon, required this.text, required this.yes, required this.onYes, required this.onNo});
  final IconData icon;
  final String text, yes;
  final VoidCallback onYes, onNo;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(height: 1.45))),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(children: [
                TextButton(onPressed: onNo, child: Text(tr('එපා', 'No thanks', 'வேண்டாம்'))),
                TextButton(onPressed: onYes, child: Text(yes, style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
          ]),
        ),
      );
}
