import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../widgets/common.dart';
import 'shell.dart';

/// Dizi sayfası: kapak, logline, karakter şeridi, bölüm listesi, "Sığınağa in".
class SeriesScreen extends StatelessWidget {
  const SeriesScreen({super.key});
  static const heroTag = 'cover-series';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: api,
      builder: (context, _) {
        final s = api.state;
        final day = s?.day ?? 0;
        final top = MediaQuery.paddingOf(context).top;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 340 + top,
              child: Stack(fit: StackFit.expand, children: [
                Hero(tag: heroTag, child: BdImage(Images.cover, placeholder: SeriesInfo.title.v, alignment: const Alignment(0, -0.5))),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x66000000), Color(0x00000000), Color(0x992B2A27), Color(0xFF2B2A27)],
                      stops: [0, 0.3, 0.7, 1],
                    ),
                  ),
                ),
                Positioned(top: top + 4, right: 12, child: const LangToggle()),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 8,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final t in SeriesInfo.tags) BdBadge(t.v, color: Palette.paper),
                    ]),
                    const SizedBox(height: 10),
                    Text(SeriesInfo.title.v, style: TextStyles.display),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(SeriesInfo.logline.v, style: TextStyles.body),
                const SizedBox(height: 8),
                Text(SeriesInfo.goal.v, style: TextStyles.body.copyWith(color: Palette.ochre, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                _DayProgress(day: day, ended: s?.ended),
                const SizedBox(height: 24),
                SectionLabel(lang.t('characters')),
                const _CharacterStrip(),
                const SizedBox(height: 24),
                SectionLabel(lang.t('episode_list')),
                for (final ep in [...api.episodes]..sort((a, b) => a.dayNo.compareTo(b.dayNo))) ...[
                  _EpisodeTile(ep: ep, day: day),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                PrimaryButton(lang.t('go_shelter'), icon: Icons.door_back_door, color: Palette.olive, onPressed: () => tab.value = 2),
                if (s?.ended != null) ...[
                  const SizedBox(height: 10),
                  SecondaryButton(lang.t('new_game'), icon: Icons.restart_alt, onPressed: api.busy ? null : api.newGame),
                ],
              ]),
            ),
          ],
        );
      },
    );
  }
}

class _DayProgress extends StatelessWidget {
  final int day;
  final String? ended;
  const _DayProgress({required this.day, this.ended});
  @override
  Widget build(BuildContext context) {
    return BdCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('${lang.t('day')} $day', style: TextStyles.title.copyWith(color: Palette.ochre)),
          Text(' / ${SeriesInfo.totalDays}', style: TextStyles.title.copyWith(color: Palette.paperDim)),
          const Spacer(),
          if (ended != null) BdBadge(lang.t('ended_$ended'), color: Palette.rust, filled: true),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: day / SeriesInfo.totalDays, minHeight: 6, color: Palette.ochre, backgroundColor: Palette.concreteDark),
        ),
      ]),
    );
  }
}

class _CharacterStrip extends StatelessWidget {
  const _CharacterStrip();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: SeriesInfo.characters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final c = SeriesInfo.characters[i];
          return SizedBox(
            width: 96,
            child: Column(children: [
              ClipOval(
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: BdImage(Images.character(c.id), placeholder: c.name.v, color: [Palette.olive, Palette.rust, Palette.ochre, Palette.olive, Palette.rust][i]),
                ),
              ),
              const SizedBox(height: 8),
              Text(c.name.v, style: TextStyles.heading.copyWith(fontSize: 14)),
              Text(c.role.v, style: TextStyles.bodyDim.copyWith(fontSize: 11, height: 1.2), textAlign: TextAlign.center, maxLines: 2),
            ]),
          );
        },
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  final Episode ep;
  final int day;
  const _EpisodeTile({required this.ep, required this.day});
  @override
  Widget build(BuildContext context) {
    final watched = ep.dayNo < day || api.choices.containsKey(ep.dayNo);
    final isToday = ep.dayNo == day && !watched;
    final playable = ep.dayNo <= day && api.mediaFor(ep).video != null;
    final (label, color, icon) = watched
        ? (lang.t('watched'), Palette.olive, Icons.check)
        : isToday
            ? (lang.t('today'), Palette.ochre, Icons.play_arrow_rounded)
            : (lang.t('lock_short'), Palette.paperDim, Icons.lock_outline);
    final chosen = api.choices[ep.dayNo];
    return Opacity(
      opacity: playable ? 1 : 0.55,
      child: BdCard(
        padding: const EdgeInsets.all(12),
        borderColor: isToday ? Palette.ochre.withValues(alpha: 0.6) : null,
        onTap: playable ? () => openEpisode(context, ep, heroTag: SeriesScreen.heroTag) : null,
        child: Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(lang.up(lang.t('day')), style: TextStyles.label.copyWith(fontSize: 9, color: color)),
              Text('${ep.dayNo}', style: TextStyles.title.copyWith(fontSize: 22, color: color)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lang.pick(ep.titleTr, ep.titleEn), style: TextStyles.heading.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: [
                BdBadge(label, color: color, icon: icon),
                if (chosen != null) BdBadge('${lang.t('your_choice')}: $chosen', color: Palette.option(chosen)),
              ]),
            ]),
          ),
          Icon(playable ? Icons.play_circle_fill : Icons.lock, color: playable ? color : Palette.paperDim, size: 30),
        ]),
      ),
    );
  }
}
