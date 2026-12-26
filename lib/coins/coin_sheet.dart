/// Coin UI: the balance chip, the "earn coins" sheet and the unlock sheet.
library;

import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../ui/theme.dart';
import 'coin_wallet.dart';
import '../i18n/lang.dart';

/// Where rewarded ads come from. Replaced in tests.
class RewardSource {
  const RewardSource();

  /// False on web / desktop / tests: there are no ads, so extras are free.
  bool get supported => AdService.instance.supported && AdService.instance.ready;
  bool get ready => AdService.instance.rewardedReady;
  void load() => AdService.instance.loadRewarded();
  Future<bool> show() => AdService.instance.showRewarded();

  /// "Watch an ad to unlock": its own ad unit (Unlock Rewarded), with the
  /// coins ad as a fallback when that one is not loaded.
  bool get unlockReady => AdService.instance.unlockRewardedReady || ready;
  void loadUnlock() {
    AdService.instance.loadUnlockRewarded();
    load();
  }

  Future<bool> showUnlock() =>
      AdService.instance.unlockRewardedReady ? AdService.instance.showUnlockRewarded() : show();

  /// Short full-screen ad (skippable after about 5 seconds).
  bool get shortReady => AdService.instance.interstitialReady;
  Future<bool> showShort() => AdService.instance.showInterstitialNow();
}

RewardSource rewardSource = const RewardSource();

/// Small "coins" chip for app bars. Tap: earn coins sheet.
class CoinChip extends StatelessWidget {
  const CoinChip({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = CoinWallet.instance;
    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ActionChip(
          key: const Key('coin_chip'),
          avatar: const Icon(Icons.monetization_on, color: brandGold, size: 18),
          label: Text('${wallet.balance}'),
          tooltip: tr('කාසි', 'Coins', 'நாணயங்கள்'),
          onPressed: () => showCoinSheet(context),
        ),
      ),
    );
  }
}

/// Watches one rewarded ad and adds the coins. Shows a snackbar either way.
Future<void> _watchAd(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final wallet = CoinWallet.instance;
  if (await wallet.adsLeftToday() <= 0) {
    messenger.showSnackBar(SnackBar(content: Text(tr('අද ad වලින් කාසි ගන්න පුළුවන් උපරිමය ඉවරයි. හෙට එන්න.', 'You\'ve reached today\'s limit for coins from ads. Come back tomorrow.', 'இன்று விளம்பரங்கள் மூலம் பெறக்கூடிய நாணய வரம்பு முடிந்தது. நாளை வாருங்கள்.'))));
    return;
  }
  if (!rewardSource.ready) {
    rewardSource.load();
    messenger.showSnackBar(SnackBar(content: Text(tr('දැනට ad එකක් නැහැ. ටිකකින් ආයෙත් බලන්න.', 'No ad available right now. Try again in a little while.', 'இப்போது விளம்பரம் இல்லை. சிறிது நேரம் கழித்து முயற்சிக்கவும்.'))));
    return;
  }
  final earned = await rewardSource.show();
  if (!earned) {
    messenger.showSnackBar(SnackBar(content: Text(tr('Ad එක අන්තිම වෙනකම් බැලුවොත් විතරයි කාසි ලැබෙන්නේ.', 'Coins are given only if you watch the ad to the end.', 'விளம்பரத்தை முழுமையாகப் பார்த்தால் மட்டுமே நாணயங்கள் கிடைக்கும்.'))));
    return;
  }
  final got = await wallet.rewardAd();
  messenger.showSnackBar(SnackBar(content: Text(tr('කාසි $got ක් ලැබුණා! දැන් ඔයාට කාසි ${wallet.balance} යි.', 'You got $got coins! You now have ${wallet.balance} coins.', '$got நாணயங்கள் கிடைத்தன! இப்போது உங்களிடம் ${wallet.balance} நாணயங்கள்.'))));
}

Widget _rulesText(BuildContext context) => Text(
      tr('Ad එකක් බැලුවම කාසි ${CoinRules.perAd} (දවසට ad ${CoinRules.adsPerDay} දක්වා). හැමදාම app එක open කළාම කාසි ${CoinRules.dailyBonus} නොමිලේ.', '${CoinRules.perAd} coins for each ad you watch (up to ${CoinRules.adsPerDay} ads a day). ${CoinRules.dailyBonus} free coins every day you open the app.', 'ஒவ்வொரு விளம்பரத்திற்கும் ${CoinRules.perAd} நாணயங்கள் (நாளொன்றுக்கு ${CoinRules.adsPerDay} விளம்பரங்கள் வரை). தினமும் app-ஐத் திறந்தால் ${CoinRules.dailyBonus} இலவச நாணயங்கள்.'),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
    );

/// Seven dots: days opened in a row towards the streak bonus.
class StreakRow extends StatelessWidget {
  const StreakRow({super.key, required this.wallet});
  final CoinWallet wallet;

  @override
  Widget build(BuildContext context) {
    final done = wallet.streak == 0 ? 0 : (wallet.streak - 1) % CoinRules.streakDays + 1;
    final left = CoinRules.streakDays - done;
    final scheme = Theme.of(context).colorScheme;
    return Column(key: const Key('streak_row'), children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < CoinRules.streakDays; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(i < done ? Icons.local_fire_department : Icons.circle_outlined,
                size: 22, color: i < done ? Colors.deepOrange : scheme.outlineVariant),
          ),
      ]),
      const SizedBox(height: 4),
      Text(
        left == 0
            ? tr('දවස් ${CoinRules.streakDays}ම app එක open කළා! කාසි ${CoinRules.streakBonus} ක් ලැබුණා.', 'You opened the app ${CoinRules.streakDays} days in a row! You got ${CoinRules.streakBonus} coins.',
                'தொடர்ந்து ${CoinRules.streakDays} நாட்கள் திறந்தீர்கள்! ${CoinRules.streakBonus} நாணயங்கள் கிடைத்தன.')
            : tr('තව දවස් $left ක් දිගටම open කළොත් කාසි ${CoinRules.streakBonus} ක් අමතරව.', 'Open the app $left more days in a row for ${CoinRules.streakBonus} extra coins.',
                'இன்னும் $left நாட்கள் தொடர்ந்து திறந்தால் ${CoinRules.streakBonus} கூடுதல் நாணயங்கள்.'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      Text(
        tr('එක දවසක් මඟ ඇරුණත් කමක් නැහැ (සතියකට එක පාරක්).', 'Missing one day is fine (once a week).', 'ஒரு நாள் தவறினாலும் பரவாயில்லை (வாரம் ஒருமுறை).'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ]);
  }
}

/// Balance + "watch an ad" button.
Future<void> showCoinSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => ListenableBuilder(
        listenable: CoinWallet.instance,
        builder: (sheetContext, _) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.monetization_on, color: brandGold, size: 48),
            Text(tr('කාසි ${CoinWallet.instance.balance}', '${CoinWallet.instance.balance} coins', '${CoinWallet.instance.balance} நாணயங்கள்'),
                style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _rulesText(sheetContext),
            const SizedBox(height: 12),
            StreakRow(wallet: CoinWallet.instance),
            const SizedBox(height: 16),
            if (rewardSource.supported)
              FilledButton.icon(
                key: const Key('watch_ad'),
                onPressed: () => _watchAd(sheetContext),
                icon: const Icon(Icons.play_circle_outline),
                label: Text(tr('Ad එකක් බලලා කාසි ${CoinRules.perAd} ගන්න', 'Watch an ad, get ${CoinRules.perAd} coins', 'விளம்பரம் பார்த்து ${CoinRules.perAd} நாணயங்கள் பெறுங்கள்')),
              )
            else
              Text(tr('මේ උපාංගයේ ad නැති නිසා අමතර දේවල් නොමිලේ.', 'There are no ads on this device, so extras are free.', 'இந்த சாதனத்தில் விளம்பரங்கள் இல்லாததால் கூடுதல் அம்சங்கள் இலவசம்.')),
          ]),
        ),
      ),
    );

/// Label for the lock buttons on locked extras.
String unlockLabel(int cost) => tr('Unlock කරන්න (ad එකක් හෝ කාසි $cost)', 'Unlock (one ad or $cost coins)', 'திறக்கவும் (ஒரு விளம்பரம் அல்லது $cost நாணயங்கள்)');

/// Makes sure [key] is unlocked. The main button plays one rewarded ad and
/// unlocks straight away (no coins step). Users with enough coins can pay
/// [cost] coins instead. Returns true when unlocked.
Future<bool> ensureUnlocked(
  BuildContext context, {
  required String key,
  required int cost,
  required String what,
}) async {
  final wallet = CoinWallet.instance;
  if (wallet.isUnlocked(key)) return true;
  // No ads on this device (web, desktop): extras are free.
  if (!rewardSource.supported) return true;
  if (!rewardSource.unlockReady) rewardSource.loadUnlock();
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: wallet,
      builder: (sheetContext, _) {
        final enough = wallet.balance >= cost;
        Future<void> watchAndUnlock() async {
          final messenger = ScaffoldMessenger.of(sheetContext);
          if (!rewardSource.unlockReady) {
            rewardSource.loadUnlock();
            messenger.showSnackBar(SnackBar(content: Text(tr('Ad එක තාම ලෝඩ් වෙනවා. ටිකකින් ආයෙත් ඔබන්න.', 'The ad is still loading. Tap again in a moment.', 'விளம்பரம் இன்னும் ஏற்றப்படுகிறது. சிறிது நேரத்தில் மீண்டும் தட்டவும்.'))));
            return;
          }
          final earned = await rewardSource.showUnlock();
          if (!earned) {
            messenger.showSnackBar(SnackBar(content: Text(tr('Ad එක අන්තිම වෙනකම් බැලුවොත් විතරයි unlock වෙන්නේ.', 'It unlocks only if you watch the ad to the end.', 'விளம்பரத்தை முழுமையாகப் பார்த்தால் மட்டுமே திறக்கும்.'))));
            return;
          }
          await wallet.unlockFree(key);
          if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Icon(Icons.lock_open, color: brandGold, size: 36),
            const SizedBox(height: 4),
            Text(what,
                textAlign: TextAlign.center,
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(tr('කෙටි ad එකක් බැලුවම මේක unlock වෙනවා. එක පාරක් unlock කළාම ආයෙ කවදාවත් ගෙවන්න ඕනෑ නැහැ.', 'Watch one short ad and this unlocks. Once unlocked, it stays open for good.', 'ஒரு சிறிய விளம்பரம் பார்த்தால் திறக்கும். ஒருமுறை திறந்தால் எப்போதும் திறந்தே இருக்கும்.'),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('unlock_ad'),
              onPressed: watchAndUnlock,
              icon: const Icon(Icons.play_circle_outline),
              label: Text(tr('Ad එකක් බලලා unlock කරන්න', 'Watch an ad to unlock', 'விளம்பரம் பார்த்துத் திறக்கவும்')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('unlock_coins'),
              onPressed: enough
                  ? () async {
                      final done = await wallet.unlock(key, cost);
                      if (sheetContext.mounted) Navigator.of(sheetContext).pop(done);
                    }
                  : null,
              icon: const Icon(Icons.monetization_on_outlined),
              label: Text(tr('නැත්නම් කාසි $cost න් (ඔයා ළඟ ${wallet.balance})', 'Or use $cost coins (you have ${wallet.balance})', 'அல்லது $cost நாணயங்கள் (உங்களிடம் ${wallet.balance})')),
            ),
            if (!enough && !rewardSource.unlockReady)
              TextButton(
                key: const Key('unlock_free'),
                onPressed: () async {
                  // No ad to show right now: don't block the user.
                  await wallet.unlockFree(key);
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
                },
                child: Text(tr('දැනට ad නැහැ. මේ පාර නොමිලේ ගන්න', 'No ad right now. Take it free this time', 'இப்போது விளம்பரம் இல்லை. இம்முறை இலவசமாகப் பெறுங்கள்')),
              ),
          ]),
        );
      },
    ),
  );
  return ok ?? false;
}

/// Called before a chart opens. The first [CoinRules.freeViewsPerDay]
/// charts a day are free; after that the user pays [CoinRules.viewCost]
/// coins or watches one short ad. Returns true when the chart may open.
Future<bool> ensureChartView(BuildContext context, String id, {String name = ''}) async {
  final wallet = CoinWallet.instance;
  if (!rewardSource.supported) return true; // no ads on this device
  if (await wallet.takeFreeView(id)) return true;
  if (!context.mounted) return false;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: wallet,
      builder: (sheetContext, _) {
        final enough = wallet.balance >= CoinRules.viewCost;
        Future<void> pass() async {
          await wallet.markViewed(id);
          if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(
              tr('අද නොමිලේ කේන්දර ${CoinRules.freeViewsPerDay} බලලා ඉවරයි', 'Today\'s ${CoinRules.freeViewsPerDay} free charts are used', 'இன்றைய ${CoinRules.freeViewsPerDay} இலவச ஜாதகங்கள் முடிந்தன'),
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              tr('${name.isEmpty ? 'මේ' : '"$name" ගේ'} කේන්දරය බලන්න කාසි ${CoinRules.viewCost} ක් දෙන්න, නැත්නම් තත්පර කීපයක ad එකක් බලන්න. අද දවස පුරාම ආයෙ ගෙවන්න ඕනෑ නැහැ.',
                  'To open ${name.isEmpty ? 'this chart' : '"$name"'}, spend ${CoinRules.viewCost} coins or watch a short ad. It stays open for the rest of today.',
                  '${name.isEmpty ? 'இந்த ஜாதகத்தை' : '"$name" ஜாதகத்தை'} பார்க்க ${CoinRules.viewCost} நாணயங்கள் அல்லது ஒரு சிறிய விளம்பரம்.'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('view_short_ad'),
              onPressed: () async {
                // No ad loaded: don't block the user.
                if (rewardSource.shortReady) await rewardSource.showShort();
                await pass();
              },
              icon: const Icon(Icons.play_circle_outline),
              label: Text(tr('කෙටි ad එකක් බලන්න', 'Watch a short ad', 'சிறிய விளம்பரம் பார்')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('view_coins'),
              onPressed: enough
                  ? () async {
                      if (await wallet.spend(CoinRules.viewCost)) await pass();
                    }
                  : null,
              icon: const Icon(Icons.monetization_on_outlined),
              label: Text(tr('කාසි ${CoinRules.viewCost} දෙන්න (ඔයා ළඟ ${wallet.balance})', 'Pay ${CoinRules.viewCost} coins (you have ${wallet.balance})', '${CoinRules.viewCost} நாணயங்கள் (உங்களிடம் ${wallet.balance})')),
            ),
          ]),
        );
      },
    ),
  );
  return ok ?? false;
}
