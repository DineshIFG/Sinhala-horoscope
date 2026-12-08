import 'package:flutter/material.dart';

import 'ads/ad_service.dart';
import 'coins/coin_wallet.dart';
import 'data/profile_store.dart';
import 'engine/ephemeris.dart';
import 'engine/horoscope.dart';
import 'i18n/lang.dart';
import 'notify/notify_service.dart';
import 'notify/reschedule.dart';
import 'ui/app_scope.dart';
import 'ui/home_screen.dart';
import 'ui/look.dart';
import 'share/referral.dart';
import 'ui/theme.dart';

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
  AdService.instance.init(); // not awaited: the app opens at once
  await NotifyService.instance.init();
  runApp(HadahanaApp(store: store));
  // Plan the next week of notifications after the first frame.
  Future.delayed(const Duration(seconds: 2), () => rescheduleNotifications(store));
  watchProfilesForNotifications(store);
  Referral.instance.checkInstall(); // friend bonus, once per install
}

class HadahanaApp extends StatelessWidget {
  const HadahanaApp({super.key, required this.store});

  final ProfileStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: ListenableBuilder(
        listenable: Listenable.merge([LangController.instance, AppLook.instance]),
        builder: (context, _) => MaterialApp(
        key: ValueKey(LangController.instance.lang), // rebuild every screen on a language change
        title: 'LagnaChat',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const HomeScreen(),
      ),
      ),
    );
  }
}
