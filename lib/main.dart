import 'package:flutter/material.dart';

import 'ads/ad_service.dart';
import 'coins/coin_wallet.dart';
import 'data/day_watch.dart';
import 'data/diary.dart';
import 'data/profile_store.dart';
import 'engine/ephemeris.dart';
import 'engine/horoscope.dart';
import 'i18n/lang.dart';
import 'notify/nakath_reminders.dart';
import 'notify/notify_service.dart';
import 'notify/reschedule.dart';
import 'ui/app_scope.dart';
import 'ui/home_screen.dart';
import 'ui/language_pick_screen.dart';
import 'ui/look.dart';
import 'ui/start_guide.dart';
import 'share/referral.dart';
import 'ui/theme.dart';
import 'app_info.dart';
import 'update/app_update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initTimeZones();
  await SwephEphemeris.init();
  final store = ProfileStore();
  await store.load();
  await CoinWallet.instance.load();
  await LangController.instance.load();
  await AppLook.instance.load();
  await Referral.instance.load();
  await StartGuide.instance.load();
  await Diary.instance.load();
  await NakathReminders.instance.load();
  await NotifyService.instance.init();
  // Ads (and their consent form) and the notification permission wait until
  // the language is picked on the very first start.
  void startServices() {
    AdService.instance.init(); // not awaited: the app opens at once
    // Plan the next week of notifications after the first frame.
    Future.delayed(const Duration(seconds: 2), () => rescheduleNotifications(store));
    watchProfilesForNotifications(store);
    // The app was left open overnight: daily coins and next week's plan.
    DayWatch.instance.start(() async {
      await CoinWallet.instance.load();
      await rescheduleNotifications(store);
    });
    // Play Store update check (Android release builds only; silent on failure).
    Future.delayed(const Duration(seconds: 3), AppUpdate.instance.check);
  }

  final firstStart = !LangController.instance.chosen;
  if (!firstStart) startServices();
  runApp(HadahanaApp(store: store, onLanguageChosen: firstStart ? startServices : null));
  Referral.instance.checkInstall(); // friend bonus, once per install
}

class HadahanaApp extends StatelessWidget {
  const HadahanaApp({super.key, required this.store, this.onLanguageChosen});

  final ProfileStore store;

  /// Called once after the first-launch language choice.
  final VoidCallback? onLanguageChosen;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: ListenableBuilder(
        listenable: Listenable.merge([LangController.instance, AppLook.instance]),
        builder: (context, _) => MaterialApp(
        key: ValueKey(LangController.instance.lang), // rebuild every screen on a language change
        title: appName,
        scaffoldMessengerKey: appMessengerKey,
        debugShowCheckedModeBanner: false,
        // Back to home from a page = natural break for a screen change ad.
        navigatorObservers: [AdRouteObserver()],
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: LangController.instance.chosen
            ? const HomeScreen()
            : LanguagePickScreen(onChosen: onLanguageChosen),
      ),
      ),
    );
  }
}
