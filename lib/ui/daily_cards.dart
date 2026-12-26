/// Small cards on the "අද" page that give a reason to come back: the
/// streak, the four parts of the day, and more.
library;

import 'package:flutter/material.dart';

import '../coins/coin_sheet.dart';
import '../coins/coin_wallet.dart';
import '../i18n/lang.dart';
import '../palapala/daily.dart';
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
