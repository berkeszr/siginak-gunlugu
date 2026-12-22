import 'package:flutter/material.dart';
import 'web_nav.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'game_api.dart';
import 'music.dart';
import 'i18n.dart';
import 'theme.dart';
import 'screens/shell.dart';
import 'config.dart';
import 'game/store.dart';
import 'game/premium.dart';
import 'game/progress.dart';
import 'game/onboarding.dart';

export 'theme.dart';

late final GameApi api;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  final prefs = await SharedPreferences.getInstance();
  lang.value = prefs.getString('lang') ?? 'en';
  lang.addListener(() => prefs.setString('lang', lang.value));
  api = GameApi();
  await gameStore.load();
  await premium.load();
  await progress.load();
  await music.load();
  // Tanıtım sitesinden gelinirse: ?lang=en|tr, ?carry=oda.sıra,... (Gün 0'da seçilen eşyalar) ve ?pack=A|B (iki yığın)
  final q = Uri.base.queryParameters;
  if (q['lang'] == 'en' || q['lang'] == 'tr') lang.value = q['lang']!;
  final carry = q['carry'];
  if (carry != null && carry.isNotEmpty) {
    gameStore.pendingPack = q['pack'];
    gameStore.pendingCarry = [
      for (final p in carry.split(','))
        if (p.split('.').length == 2 && int.tryParse(p.split('.')[1]) != null) (p.split('.')[0], int.parse(p.split('.')[1])),
    ];
    if (!premium.onboarded) premium.finishOnboarding(); // tanıtımı sitede gördü
    // Sitede kapağı kapatıp "Gün 1'e devam" demek yeni bir oyun demek: eski oyun varsa yerine geçer.
    gameStore.startFromCarry();
    gameStore.openOnArrival = true;
  }
  // Tek seferlik parametreler adreste kalmasın: sayfa yenilenince oyun yeniden kurulmasın.
  clearLaunchQuery();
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
        builder: (_, child) => Listener(onPointerUp: (_) => music.touch(), behavior: HitTestBehavior.translucent, child: child),
        // İlk açılışta tanıtım, sonra uygulama
        home: ListenableBuilder(listenable: premium, builder: (_, __) => premium.onboarded ? const AppShell() : const OnboardingScreen()),
      ),
    );
  }
}
