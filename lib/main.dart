import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'game_api.dart';
import 'i18n.dart';
import 'theme.dart';
import 'screens/shell.dart';
import 'config.dart';
import 'game/store.dart';
import 'game/premium.dart';
import 'game/onboarding.dart';

export 'theme.dart';

late final GameApi api;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  final prefs = await SharedPreferences.getInstance();
  lang.value = prefs.getString('lang') ?? 'tr';
  lang.addListener(() => prefs.setString('lang', lang.value));
  api = GameApi();
  await gameStore.load();
  await premium.load();
  runApp(const BunkerApp());
}

class BunkerApp extends StatelessWidget {
  const BunkerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: lang,
      builder: (_, __, ___) => MaterialApp(
        title: lang.t('app_title'),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // İlk açılışta tanıtım, sonra uygulama
        home: ListenableBuilder(listenable: premium, builder: (_, __) => premium.onboarded ? const AppShell() : const OnboardingScreen()),
      ),
    );
  }
}
