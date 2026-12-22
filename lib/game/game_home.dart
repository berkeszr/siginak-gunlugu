import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'events.dart';
import 'game_screen.dart';
import 'onboarding.dart';
import 'progress.dart';
import 'secrets.dart';
import 'store.dart';
import 'texts.dart';
import '../web_nav.dart';
import 'ui_common.dart';

/// 1. sekme: Oyun. İlk giriş "Oyuna başla", kayıt varsa "Devam et".
class GameHome extends StatelessWidget {
  const GameHome({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([gameStore, progress]),
      builder: (context, _) {
        final g = gameStore.game;
        final going = gameStore.inProgress;
        final top = MediaQuery.paddingOf(context).top;
        if (gameStore.openOnArrival && going) {
          gameStore.openOnArrival = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) GameScreen.open(context);
          });
        }
        return ListView(padding: EdgeInsets.zero, children: [
          SizedBox(
            height: 260 + top,
            child: Stack(fit: StackFit.expand, children: [
              BdImage(Images.cover, placeholder: SeriesInfo.title.v, alignment: const Alignment(0, -0.5)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x55000000), Color(0x00000000), Color(0xCC2B2A27), Color(0xFF2B2A27)], stops: [0, 0.3, 0.75, 1]),
                ),
              ),
              Positioned(top: top + 4, right: 12, child: const Row(children: [MusicToggle(), LangToggle()])),
              Positioned(
                left: 16,
                right: 16,
                bottom: 8,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(SeriesInfo.title.v, style: TextStyles.display),
                  const SizedBox(height: 6),
                  Text(SeriesInfo.goal.v, style: TextStyles.body.copyWith(color: Palette.ochre, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(SeriesInfo.logline.v, style: TextStyles.body),
              const SizedBox(height: 20),
              if (gameStore.pendingCarry != null) ...[
                PrimaryButton(lang.pick('Siteden gelen eşyalarla başla', 'Start with the items you carried'), icon: Icons.backpack_outlined, onPressed: () async {
                  final ok = !going ||
                      await confirmDialog(
                        context,
                        icon: Icons.backpack_outlined,
                        title: lang.pick('Yeni oyun başlasın mı?', 'Start a new game?'),
                        body: lang.pick('Sitede seçtiğin eşyalarla yeni oyun başlar. Gün ${g!.s.day} kaydın silinir.', 'A new game starts with the items you picked on the website. Your day ${g!.s.day} save will be deleted.'),
                        yes: lang.pick('Başla', 'Start'),
                        no: lang.pick('Vazgeç', 'Cancel'),
                      );
                  if (ok && context.mounted) {
                    gameStore.startFromCarry();
                    GameScreen.open(context);
                  }
                }),
                const SizedBox(height: 10),
              ],
              if (going) ...[
                PrimaryButton(lang.pick('Devam et · Gün ${g!.s.day}${g.hard ? ' · Zor' : ''}', 'Continue · Day ${g.s.day}${g.hard ? ' · Hard' : ''}'), icon: Icons.play_arrow_rounded, onPressed: () => GameScreen.open(context)),
                const SizedBox(height: 10),
                SecondaryButton(lang.pick('Yeni oyun', 'New game'), icon: Icons.restart_alt, onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    icon: Icons.restart_alt,
                    title: lang.pick('Yeni oyun başlasın mı?', 'Start a new game?'),
                    body: lang.pick('Gün ${g.s.day} kaydın silinecek. Bu geri alınamaz.', 'Your day ${g.s.day} save will be deleted. This can\'t be undone.'),
                    yes: lang.pick('Baştan başla', 'Start over'),
                    no: lang.pick('Vazgeç', 'Cancel'),
                  );
                  if (ok && context.mounted) await _start(context);
                }),
              ] else
                PrimaryButton(lang.pick('Oyuna başla', 'Start the game'), icon: Icons.play_arrow_rounded, onPressed: () => _start(context)),
              if (g != null && !going && g.s.ending != null) ...[
                const SizedBox(height: 8),
                Text(lang.pick('Son oyun: ${endings[g.s.ending]!.title.tr}, Gün ${g.s.day}', 'Last game: ${endings[g.s.ending]!.title.en}, day ${g.s.day}'), style: TextStyles.bodyDim, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 26),
              const _Collection(),
              const SizedBox(height: 22),
              SectionLabel(lang.pick('Aile', 'The family')),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final c in SeriesInfo.characters)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: SizedBox(
                        width: 108,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(height: 92, width: 108, child: BdImage(Images.character(c.id), placeholder: c.name.v, alignment: const Alignment(0, -0.6)))),
                          const SizedBox(height: 4),
                          Text(c.name.v, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                          Text(c.role.v, style: TextStyles.bodyDim.copyWith(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 20),
              SectionLabel(lang.pick('Nasıl oynanır', 'How to play')),
              const SizedBox(height: 8),
              for (final (icon, t) in [
                (Icons.wb_sunny_outlined, lang.pick('Her sabah yemeği ve suyu paylaştır.', 'Every morning, share out food and water.')),
                (Icons.door_front_door_outlined, lang.pick('Her gün bir olay olur: kapı çalınır, bir şey bozulur, biri hastalanır. İki seçenekten birini seç.', 'Every day something happens: a knock, a breakdown, a fever. Pick one of the options.')),
                (Icons.hiking, lang.pick('Akşam birini keşfe gönder, moral eşyası kullan, hastaları tedavi et.', 'In the evening send someone scavenging, use morale items, treat the sick.')),
                (Icons.flag_outlined, lang.pick('Amaç: 20 gün boyunca hem hayatta hem aklı başında kalmak.', 'Goal: stay alive, and sane, for 20 days.')),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, color: Palette.ochre, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text(t, style: TextStyles.body)),
                  ]),
                ),
              const SizedBox(height: 8),
              SecondaryButton(lang.pick('Tanıtımı yeniden izle', 'Watch the intro again'), icon: Icons.slideshow_outlined, onPressed: () => OnboardingScreen.replayFrom(context)),
            ]),
          ),
        ]);
      },
    );
  }
}

/// Yeni oyun: zor mod açıldıysa önce zorluk sorulur (dışarı dokunmak vazgeçer).
Future<void> _start(BuildContext context) async {
  var hard = false;
  if (progress.hardUnlocked) {
    final pick = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => BdDialog(
        icon: Icons.local_fire_department_outlined,
        title: lang.pick('Hangi zorluk?', 'Which difficulty?'),
        body: Text(
          lang.pick('Zor mod: Gün 0\'da 8 eşya, akıl sağlığı her gün 2 puan daha hızlı düşer, hastalık riski %30 fazla, konvoy için 1 bilgi daha gerekir.',
              'Hard mode: 8 items on day 0, sanity drops 2 points faster each day, 30% more illness, and the convoy needs one more piece of information.'),
          style: TextStyles.body.copyWith(color: Palette.paperDim),
        ),
        actions: [
          PrimaryButton(lang.pick('Normal', 'Normal'), onPressed: () => Navigator.pop(ctx, false)),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: SecondaryButton(lang.pick('Zor', 'Hard'), icon: Icons.local_fire_department_outlined, onPressed: () => Navigator.pop(ctx, true))),
        ],
      ),
    );
    if (pick == null) return;
    hard = pick;
  }
  if (!context.mounted) return;
  // Web'de normal oyun sitenin Gün 0 sayfasıyla (5 oda, çizilmiş eşyalar) başlar; seçilenler ?carry= ile geri gelir.
  // Zor modda 8 eşya sınırı var, o yüzden zor mod uygulamanın kendi eşya toplamasıyla başlar.
  if (!hard && canOpenHouseRaid) {
    openHouseRaid(lang.value);
    return;
  }
  gameStore.newGame(hard: hard);
  GameScreen.open(context);
}

/// Sonlar ve gizli sahneler koleksiyonu: görülenler adıyla, görülmeyenler kilitli.
class _Collection extends StatelessWidget {
  const _Collection();

  @override
  Widget build(BuildContext context) {
    final seen = progress.endings;
    final found = progress.secrets;
    Widget locked() => BdBadge('???', icon: Icons.lock_outline, color: Palette.paperDim);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionLabel(lang.pick('Sonlar · ${seen.length}/${endings.length}', 'Endings · ${seen.length}/${endings.length}')),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final e in endings.entries)
          seen.contains(e.key)
              ? BdBadge(e.value.title.v, icon: e.value.good ? Icons.wb_sunny_outlined : Icons.nightlight_outlined, color: Palette.ochre)
              : locked(),
      ]),
      const SizedBox(height: 16),
      SectionLabel(lang.pick('Gizli sahneler · ${found.length}/${secretIds.length}', 'Secret scenes · ${found.length}/${secretIds.length}')),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final id in secretIds) found.contains(id) ? BdBadge(events[id]!.title.v, icon: Icons.auto_awesome_outlined, color: Palette.ochre) : locked(),
      ]),
      const SizedBox(height: 10),
      Text(
        progress.hardUnlocked
            ? lang.pick('Zor mod açık: yeni oyunda seçebilirsin.', 'Hard mode unlocked: pick it when you start a new game.')
            : lang.pick('Bir oyunu sonuna kadar oyna: zor mod açılır.', 'Finish one game to unlock hard mode.'),
        style: TextStyles.bodyDim,
      ),
    ]);
  }
}
