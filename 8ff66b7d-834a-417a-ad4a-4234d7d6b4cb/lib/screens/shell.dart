import 'package:flutter/material.dart';
import '../i18n.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../game/game_home.dart';
import 'episode_screen.dart';
import 'videos_screen.dart';

/// Alt gezinme: Oyun · Videolar. Oyun internetsiz çalışır; Videolar ayrı yüklenir.
final tab = ValueNotifier<int>(0);

/// Eski ekranların kullandığı yardımcı (Bunker bölümünü oynatıcıda açar).
void openEpisode(BuildContext context, Episode ep, {String? heroTag}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EpisodeScreen(episode: ep, heroTag: heroTag)));
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, i, _) => Scaffold(
        body: GrainBackground(
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: IndexedStack(index: i, children: const [GameHome(), _LazyVideos()]))),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (v) => tab.value = v,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.sports_esports_outlined), selectedIcon: const Icon(Icons.sports_esports), label: lang.pick('Oyun', 'Game')),
            NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie), label: lang.pick('Videolar', 'Videos')),
          ],
        ),
      ),
    );
  }
}

/// Videolar sekmesi ilk açılana kadar ağ isteği yapılmaz.
class _LazyVideos extends StatefulWidget {
  const _LazyVideos();
  @override
  State<_LazyVideos> createState() => _LazyVideosState();
}

class _LazyVideosState extends State<_LazyVideos> {
  bool _started = false;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, i, _) {
        if (i == 1) _started = true;
        return _started ? const VideosScreen() : const SizedBox();
      },
    );
  }
}
