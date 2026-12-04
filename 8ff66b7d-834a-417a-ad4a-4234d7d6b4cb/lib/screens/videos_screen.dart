import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../content.dart';
import '../i18n.dart';
import '../models.dart';
import '../series.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'episode_screen.dart';
import 'story_screens.dart';

/// 2. sekme: Videolar. Oyundan bağımsız; internet gerekir.
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});
  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

List<Episode> _bunkerEps = [];
bool _loaded = false;

class _VideosScreenState extends State<VideosScreen> {
  late Future<void> _f = _load();

  Future<void> _load() async {
    if (_loaded) return;
    final db = Supabase.instance.client;
    if (db.auth.currentSession == null) await db.auth.signInAnonymously();
    final rows = await db.from('episodes').select();
    _bunkerEps = (rows as List).map((e) => Episode.fromJson(e as Map<String, dynamic>)).toList()..sort((a, b) => a.dayNo.compareTo(b.dayNo));
    await seriesRepo.load();
    _loaded = true;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return FutureBuilder(
      future: _f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wifi_off, size: 40, color: Palette.paperDim),
                const SizedBox(height: 12),
                Text(lang.pick('Videolar yüklenemedi. İnternet bağlantını kontrol et.', 'Couldn\'t load videos. Check your connection.'), style: TextStyles.body, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                PrimaryButton(lang.pick('Tekrar dene', 'Retry'), icon: Icons.refresh, onPressed: () => setState(() => _f = _load())),
              ]),
            ),
          );
        }
        final tiles = <(String, String, EpisodeMedia)>[
          for (final e in _bunkerEps) ...[
            (e.titleTr, e.titleEn, EpisodeMedia(e.videoClean, e.srtEn, e.srtTr)),
            for (final k in e.variants.keys)
              ('${e.titleTr} ($k)', '${e.titleEn} ($k)', e.media(k)),
          ],
        ];
        final stories = seriesRepo.stories;
        return ListenableBuilder(
          listenable: lang,
          builder: (context, _) => ListView(padding: EdgeInsets.fromLTRB(16, top + 12, 16, 32), children: [
            Row(children: [
              Expanded(child: Text(lang.pick('Videolar', 'Videos'), style: TextStyles.display.copyWith(fontSize: 30))),
              const LangToggle(),
            ]),
            const SizedBox(height: 4),
            Text(lang.pick('Kafa dağıtmalık kısa diziler. Oyundan bağımsız.', 'Short series to unwind. Separate from the game.'), style: TextStyles.bodyDim),
            const SizedBox(height: 18),
            if (stories.isNotEmpty) ...[
              SectionLabel(lang.pick('Diziler', 'Series')),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 3 / 4,
                children: [for (final s in stories) StorySeriesCard(series: s)],
              ),
              const SizedBox(height: 18),
            ],
            if (tiles.isNotEmpty) ...[
              SectionLabel(SeriesInfo.title.v),
              const SizedBox(height: 8),
              for (final (tr, en, m) in tiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BdCard(
                    onTap: m.video == null ? null : () => _play(context, tr, en, m),
                    padding: const EdgeInsets.all(8),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(10), child: const SizedBox(width: 64, height: 86, child: BdImage(Images.bunker))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(lang.pick(tr, en), style: TextStyles.body.copyWith(fontWeight: FontWeight.w700))),
                      Icon(m.video == null ? Icons.lock_outline : Icons.play_circle_fill, color: Palette.ochre, size: 32),
                    ]),
                  ),
                ),
            ],
          ]),
        );
      },
    );
  }

  void _play(BuildContext context, String tr, String en, EpisodeMedia m) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayerScreen(
        titleTr: tr,
        titleEn: en,
        media: m,
        decision: (ctx) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(lang.pick('Bölüm bitti', 'Episode over'), style: TextStyles.title),
              const SizedBox(height: 16),
              PrimaryButton(lang.pick('Kapat', 'Close'), icon: Icons.close, onPressed: () => Navigator.of(ctx).pop()),
            ]),
          ),
        ),
      ),
    ));
  }
}
