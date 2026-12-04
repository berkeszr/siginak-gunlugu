import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../series.dart';
import '../widgets/common.dart';
import 'shell.dart';
import 'story_screens.dart';

/// Vitrin: öne çıkan dizi, nasıl çalışır, yakında gelenler.
class ShowcaseScreen extends StatelessWidget {
  const ShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([api, seriesRepo]),
      builder: (context, _) {
        final day = api.state?.day ?? 0;
        final stories = seriesRepo.stories;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(children: [
                Expanded(child: Text(lang.up(lang.t('platform')), style: TextStyles.label)),
                const LangToggle(),
              ]),
              const SizedBox(height: 8),
              Reveal(child: _FeaturedCard(day: day)),
              const SizedBox(height: 28),
              Reveal(delayMs: 80, child: SectionLabel(lang.t('how_title'))),
              const Reveal(delayMs: 80, child: _HowItWorks()),
              if (stories.isNotEmpty) ...[
                const SizedBox(height: 28),
                Reveal(delayMs: 110, child: SectionLabel(lang.t('more_series'))),
                Reveal(
                  delayMs: 110,
                  child: LayoutBuilder(builder: (context, c) {
                    final w = (c.maxWidth - 12) / 2;
                    return Wrap(spacing: 12, runSpacing: 12, children: [
                      for (final s in stories) SizedBox(width: w, child: StorySeriesCard(series: s)),
                    ]);
                  }),
                ),
              ],
              const SizedBox(height: 28),
              Reveal(delayMs: 140, child: SectionLabel(lang.t('coming_soon'))),
              Reveal(
                delayMs: 140,
                child: Row(children: [
                  for (final (i, c) in ConceptSeries.list.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _ComingSoonCard(c)),
                  ],
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final int day;
  const _FeaturedCard({required this.day});
  static const heroTag = 'cover-showcase';
  static const _shadow = [Shadow(blurRadius: 12, color: Color(0xCC000000))];

  @override
  Widget build(BuildContext context) {
    final ep = api.episodeForDay(day);
    final watchable = ep != null && api.mediaFor(ep).video != null;
    final ended = api.state?.ended;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 4 / 5.4,
        child: Stack(fit: StackFit.expand, children: [
          Hero(tag: heroTag, child: BdImage(Images.cover, placeholder: SeriesInfo.title.v, alignment: const Alignment(0, -0.35))),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0x8C151413), Color(0xF2151413)],
                stops: [0.28, 0.55, 0.8],
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: BdBadge(lang.t('featured'), color: Palette.ochre, filled: true, icon: Icons.star_rounded),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: BdBadge('${lang.t('day')} $day / ${SeriesInfo.totalDays}', color: Palette.paper),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(SeriesInfo.title.v, style: TextStyles.display.copyWith(shadows: _shadow)),
              const SizedBox(height: 8),
              Text(SeriesInfo.logline.v, style: TextStyles.body.copyWith(fontSize: 14, shadows: _shadow), maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 16),
              if (ended != null)
                PrimaryButton(lang.t('ended_$ended'), icon: Icons.flag, color: Palette.rust, onPressed: () => tab.value = 1)
              else
                PrimaryButton(
                  watchable ? lang.tn('watch_day', day) : lang.tn('day_soon', day),
                  icon: watchable ? Icons.play_arrow_rounded : Icons.schedule,
                  onPressed: watchable ? () => openEpisode(context, ep, heroTag: heroTag) : null,
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SecondaryButton(lang.t('go_series'), icon: Icons.info_outline, onPressed: () => tab.value = 1),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.play_circle_outline, 'how_1', 'how_1d'),
      (Icons.call_split, 'how_2', 'how_2d'),
      (Icons.auto_stories_outlined, 'how_3', 'how_3d'),
    ];
    return BdCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, s) in steps.indexed) ...[
          if (i > 0) Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(Icons.chevron_right, size: 18, color: Palette.paper.withValues(alpha: 0.3)),
          ),
          Expanded(
            child: Column(children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: [Palette.olive, Palette.ochre, Palette.rust][i].withValues(alpha: 0.2),
                child: Icon(s.$1, color: [Palette.paper, Palette.ochre, Palette.rust][i]),
              ),
              const SizedBox(height: 8),
              Text(lang.t(s.$2), style: TextStyles.heading.copyWith(fontSize: 14), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(lang.t(s.$3), style: TextStyles.bodyDim.copyWith(fontSize: 12), textAlign: TextAlign.center),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// İzlenemez: dokunmaya tepki vermez, "Yakında" yazar.
class _ComingSoonCard extends StatelessWidget {
  final ConceptSeries c;
  const _ComingSoonCard(this.c);
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${c.title.v}, ${lang.t('coming_soon')}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.card),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Stack(fit: StackFit.expand, children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(c.colorA), Color(c.colorB)]),
              ),
            ),
            ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                BdBadge(lang.t('coming_soon'), color: Palette.paper, icon: Icons.lock_clock),
                const Spacer(),
                Text(c.title.v, style: TextStyles.title.copyWith(fontSize: 20)),
                const SizedBox(height: 4),
                Text(c.line.v, style: TextStyles.bodyDim.copyWith(fontSize: 12), maxLines: 3, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
