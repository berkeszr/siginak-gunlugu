import 'package:flutter/material.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../series.dart';
import '../widgets/common.dart';
import 'episode_screen.dart';
import 'family_screen.dart';
import 'home_screen.dart';
import 'series_screen.dart';

/// Alt gezinme: Vitrin · Dizi · Sığınak. Oynatıcı bu çubuğun dışında tam ekran açılır.
final tab = ValueNotifier<int>(0);

/// Bölümü oynatıcıda açar. [heroTag] kapak görselinin geldiği yer.
void openEpisode(BuildContext context, Episode ep, {String? heroTag}) {
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: Motion.of(context, Motion.slow),
    reverseTransitionDuration: Motion.of(context, Motion.medium),
    pageBuilder: (_, __, ___) => EpisodeScreen(episode: ep, heroTag: heroTag),
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Motion.curve), child: child),
  ));
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late Future<void> _boot = _bootAll();

  /// Önce Bunker (oyun), sonra diğer diziler. Dizi tabloları yoksa uygulama yine açılır.
  Future<void> _bootAll() async {
    await api.bootstrap();
    await seriesRepo.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _boot,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const _Splash();
        if (snap.hasError) {
          return _Splash(error: '${snap.error}', onRetry: () => setState(() => _boot = _bootAll()));
        }
        return ValueListenableBuilder<int>(
          valueListenable: tab,
          builder: (context, i, _) => Scaffold(
            body: GrainBackground(
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.fast),
                switchInCurve: Motion.curve,
                child: KeyedSubtree(
                  key: ValueKey(i),
                  child: switch (i) { 0 => const ShowcaseScreen(), 1 => const SeriesScreen(), _ => const FamilyScreen() },
                ),
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (v) => tab.value = v,
              destinations: [
                NavigationDestination(icon: const Icon(Icons.auto_awesome_mosaic_outlined), selectedIcon: const Icon(Icons.auto_awesome_mosaic), label: lang.t('tab_showcase')),
                NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie), label: lang.t('tab_series')),
                NavigationDestination(icon: const Icon(Icons.door_back_door_outlined), selectedIcon: const Icon(Icons.door_back_door), label: lang.t('tab_shelter')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  final String? error;
  final VoidCallback? onRetry;
  const _Splash({this.error, this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GrainBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(lang.t('app_title'), style: TextStyles.display, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (error == null) ...[
                  const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  const SizedBox(height: 14),
                  Text(lang.t('loading'), style: TextStyles.bodyDim),
                ] else ...[
                  Text(lang.t('load_error'), style: TextStyles.heading),
                  const SizedBox(height: 8),
                  Text(error!, style: TextStyles.bodyDim, textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 20),
                  PrimaryButton(lang.t('retry'), icon: Icons.refresh, onPressed: onRetry),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
