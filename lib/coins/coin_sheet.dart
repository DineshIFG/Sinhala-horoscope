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
  messenger.showSnackBar(SnackBar(content: Text(tr('කාසි $got ක් ලැබුණා! දැන් ඔබට කාසි ${wallet.balance} යි.', 'You got $got coins! You now have ${wallet.balance} coins.', '$got நாணயங்கள் கிடைத்தன! இப்போது உங்களிடம் ${wallet.balance} நாணயங்கள்.'))));
}

Widget _rulesText(BuildContext context) => Text(
      tr('Ad එකක් බැලුවම කාසි ${CoinRules.perAd} (දවසට ad ${CoinRules.adsPerDay} දක්වා). හැමදාම app එක open කළාම කාසි ${CoinRules.dailyBonus} නොමිලේ.', '${CoinRules.perAd} coins for each ad you watch (up to ${CoinRules.adsPerDay} ads a day). ${CoinRules.dailyBonus} free coins every day you open the app.', 'ஒவ்வொரு விளம்பரத்திற்கும் ${CoinRules.perAd} நாணயங்கள் (நாளொன்றுக்கு ${CoinRules.adsPerDay} விளம்பரங்கள் வரை). தினமும் app-ஐத் திறந்தால் ${CoinRules.dailyBonus} இலவச நாணயங்கள்.'),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
    );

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

/// Makes sure [key] is unlocked, asking the user to spend [cost] coins
/// (and, if short, to watch ads first). Returns true when unlocked.
Future<bool> ensureUnlocked(
  BuildContext context, {
  required String key,
  required int cost,
  required String what,
}) async {
  final wallet = CoinWallet.instance;
  if (wallet.isUnlocked(key)) return true;
  // No ads on this device (web, desktop): nothing to earn coins with.
  if (!rewardSource.supported) return true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: wallet,
      builder: (sheetContext, _) {
        final enough = wallet.balance >= cost;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(what,
                textAlign: TextAlign.center,
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(tr('කාසි $cost යි. ඔබ ළඟ කාසි ${wallet.balance} යි. එක පාරක් unlock කළාම ආයෙ ගෙවන්න ඕනෑ නැහැ.', 'It costs $cost coins. You have ${wallet.balance}. Once unlocked, you never pay again.', 'இதற்கு $cost நாணயங்கள். உங்களிடம் ${wallet.balance} உள்ளன. ஒருமுறை திறந்தால் மீண்டும் செலுத்த வேண்டியதில்லை.'),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('unlock_coins'),
              onPressed: enough
                  ? () async {
                      final done = await wallet.unlock(key, cost);
                      if (sheetContext.mounted) Navigator.of(sheetContext).pop(done);
                    }
                  : null,
              icon: const Icon(Icons.lock_open),
              label: Text(tr('කාසි $cost න් unlock කරන්න', 'Unlock for $cost coins', '$cost நாணயங்களில் திறக்கவும்')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('watch_ad'),
              onPressed: () => _watchAd(sheetContext),
              icon: const Icon(Icons.play_circle_outline),
              label: Text(tr('Ad එකක් බලලා කාසි ${CoinRules.perAd} ගන්න', 'Watch an ad, get ${CoinRules.perAd} coins', 'விளம்பரம் பார்த்து ${CoinRules.perAd} நாணயங்கள் பெறுங்கள்')),
            ),
            if (!enough && !rewardSource.ready)
              TextButton(
                key: const Key('unlock_free'),
                onPressed: () async {
                  // No ad to show right now: don't block the user.
                  await wallet.unlockFree(key);
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
                },
                child: Text(tr('දැනට ad නැහැ. මේ පාර නොමිලේ ගන්න', 'No ad right now. Take it free this time', 'இப்போது விளம்பரம் இல்லை. இம்முறை இலவசமாகப் பெறுங்கள்')),
              ),
            const SizedBox(height: 8),
            _rulesText(sheetContext),
          ]),
        );
      },
    ),
  );
  return ok ?? false;
}
