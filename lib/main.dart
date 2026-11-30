import 'package:material_ui/material_ui.dart';

import 'engine/ephemeris.dart';
import 'engine/horoscope.dart';
import 'ui/input_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initTimeZones();
  await SwephEphemeris.init();
  runApp(const HadahanaApp());
}

class HadahanaApp extends StatelessWidget {
  const HadahanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadahana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B1E3F)),
        fontFamily: 'NotoSansSinhala',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8B1E3F), brightness: Brightness.dark),
        fontFamily: 'NotoSansSinhala',
      ),
      home: const InputScreen(),
    );
  }
}
