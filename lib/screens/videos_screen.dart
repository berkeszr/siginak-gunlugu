import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../content.dart';
import '../game/events.dart';
import '../game/game_screen.dart';
import '../game/progress.dart';
import '../game/store.dart';
import '../game/story.dart';
import '../game/ui_common.dart';
import '../game/videos.dart';
import '../i18n.dart';
import '../series.dart';
import '../theme.dart';
import '../web_nav.dart';
import '../widgets/common.dart';
import 'cost_screen.dart';
import 'story_screens.dart';

/// 2. sekme: Videolar. Üstte oyuncunun açtığı bölümler (telefondaki kayıttan, beklemeden),
/// altta oyundan bağımsız diziler (Supabase; gelmezse sessizce gizlenir).
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});
  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  @override
  void initState() {
    super.initState();
    if (seriesRepo.stories.isEmpty) _loadSeries();
  }

  Future<void> _loadSeries() async {
    try {
      final db = Supabase.instance.client;
      if (db.auth.currentSession == null) await db.auth.signInAnonymously().timeout(const Duration(seconds: 10));
      await seriesRepo.load().timeout(const Duration(seconds: 10));
    } catch (_) {} // veritabanı uyuyorsa ya da internet yoksa bölüm arşivi yine çalışır
  }

  bool _open(int day) {
    if (day == 0 || progress.watched.containsKey(day)) return true;
    if (!progress.storySeen.contains(day)) return false;
    // Bugünün olayı daha açılmadıysa sürpriz bozulmasın.
    final s = gameStore.game?.s;
    return !(s != null && s.day == day && s.phase == 'morning');
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ListenableBuilder(
      listenable: Listenable.merge([lang, progress, gameStore, seriesRepo]),
      builder: (context, _) {
        final stories = seriesRepo.stories;
        final n = [for (var d = 0; d <= 20; d++) if (_open(d)) d].length;
        return ListView(padding: EdgeInsets.fromLTRB(16, top + 12, 16, 32), children: [
          Row(children: [
            Expanded(child: Text(lang.pick('Videolar', 'Videos'), style: TextStyles.display.copyWith(fontSize: 30))),
            const LangToggle(),
          ]),
          const SizedBox(height: 4),
          Text(lang.pick('Oyunda ulaştığın her günün bölümü burada açılır.', 'Every day you reach in the game unlocks its episode here.'), style: TextStyles.bodyDim),
          const SizedBox(height: 18),
          SectionLabel('${SeriesInfo.title.v} · $n/21'),
          for (var d = 0; d <= 20; d++) _dayTile(context, d),
          const SizedBox(height: 18),
          SectionLabel(lang.pick('Sahne arkası', 'Behind the scenes')),
          if (canOpenHouseRaid)
            _linkTile(Icons.how_to_vote_outlined, lang.pick('Canlı oylama', 'Live vote'), lang.pick('Bölümü birlikte izleyin, herkes telefonundan oy versin.', 'Watch together while everyone votes on their phone.'), () => openLiveShow(lang.value)),
          _linkTile(Icons.receipt_long_outlined, lang.pick('Bölümlerin maliyeti', 'What the episodes cost'), lang.pick('Her günün yapımında harcanan kredi.', 'The credits spent on making each day.'), () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CostScreen()))),
          if (stories.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionLabel(lang.pick('Başka diziler', 'Other series')),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 3 / 4,
              children: [for (final s in stories) StorySeriesCard(series: s)],
            ),
          ],
        ]);
      },
    );
  }

  Widget _linkTile(IconData icon, String title, String text, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: BdCard(
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(icon, color: Palette.ochre, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                Text(text, style: TextStyles.bodyDim),
              ]),
            ),
            const Icon(Icons.chevron_right, color: Palette.paperDim),
          ]),
        ),
      );

  Widget _dayTile(BuildContext context, int d) {
    final open = _open(d);
    final ev = d == 0 ? null : events[storyDays[d]]!;
    final title = d == 0 ? lang.pick('Son dakikalar', 'The last minutes') : ev!.title.v;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BdCard(
        onTap: open ? () => WatchVideoButton.open(context, d == 0 ? 'd00_ep' : archiveEpisode(d, progress.watched[d]), title) : null,
        padding: const EdgeInsets.all(8),
        child: Opacity(
          opacity: open ? 1 : 0.5,
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 104,
                height: 60,
                child: open ? BdImage(d == 0 ? gameImage('scavenge') : eventImage(ev!.id)) : const ColoredBox(color: Palette.concreteDark, child: Icon(Icons.lock_outline, color: Palette.paperDim)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lang.pick('Gün $d', 'Day $d'), style: TextStyles.bodyDim.copyWith(fontSize: 13)),
                Text(open ? title : '???', style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
            if (open) const Icon(Icons.play_circle_fill, color: Palette.ochre, size: 32),
          ]),
        ),
      ),
    );
  }
}
