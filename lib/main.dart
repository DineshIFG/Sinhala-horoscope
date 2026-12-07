import 'package:flutter/material.dart';

import 'ads/ad_service.dart';
import 'data/profile_store.dart';
import 'engine/ephemeris.dart';
import 'engine/horoscope.dart';
import 'ui/app_scope.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initTimeZones();
  await SwephEphemeris.init();
  final store = ProfileStore();
  await store.load();
  AdService.instance.init(); // not awaited: the app opens at once
  runApp(HadahanaApp(store: store));
}

class HadahanaApp extends StatelessWidget {
  const HadahanaApp({super.key, required this.store});

  final ProfileStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: MaterialApp(
        title: 'LagnaChat',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const HomeScreen(),
      ),
    );
  }
}
