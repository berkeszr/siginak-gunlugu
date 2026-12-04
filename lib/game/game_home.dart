import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';
import 'store.dart';
import 'texts.dart';

/// 1. sekme: Oyun. İlk giriş "Oyuna başla", kayıt varsa "Devam et".
class GameHome extends StatelessWidget {
  const GameHome({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameStore,
      builder: (context, _) {
        final g = gameStore.game;
        final going = gameStore.inProgress;
        final top = MediaQuery.paddingOf(context).top;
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
              Positioned(top: top + 4, right: 12, child: const LangToggle()),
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
              if (going) ...[
                PrimaryButton(lang.pick('Devam et · Gün ${g!.s.day}', 'Continue · Day ${g.s.day}'), icon: Icons.play_arrow_rounded, onPressed: () => GameScreen.open(context)),
                const SizedBox(height: 10),
                SecondaryButton(lang.pick('Yeni oyun', 'New game'), icon: Icons.restart_alt, onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: Palette.concrete,
                      title: Text(lang.pick('Yeni oyun?', 'New game?'), style: TextStyles.heading),
                      content: Text(lang.pick('Mevcut oyunun silinecek.', 'Your current game will be lost.'), style: TextStyles.body),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(lang.pick('Vazgeç', 'Cancel'))),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(lang.pick('Baştan başla', 'Start over'))),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    gameStore.newGame();
                    GameScreen.open(context);
                  }
                }),
              ] else
                PrimaryButton(lang.pick('Oyuna başla', 'Start the game'), icon: Icons.play_arrow_rounded, onPressed: () {
                  gameStore.newGame();
                  GameScreen.open(context);
                }),
              if (g != null && !going && g.s.ending != null) ...[
                const SizedBox(height: 8),
                Text(lang.pick('Son oyun: ${endings[g.s.ending]!.title.tr}, Gün ${g.s.day}', 'Last game: ${endings[g.s.ending]!.title.en}, day ${g.s.day}'), style: TextStyles.bodyDim, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 26),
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
                (Icons.flag_outlined, lang.pick('Amaç: 40 gün boyunca hem hayatta hem aklı başında kalmak.', 'Goal: stay alive, and sane, for 40 days.')),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, color: Palette.ochre, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text(t, style: TextStyles.body)),
                  ]),
                ),
            ]),
          ),
        ]);
      },
    );
  }
}
