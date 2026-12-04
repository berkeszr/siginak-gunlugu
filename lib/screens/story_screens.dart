import 'package:flutter/material.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../series.dart';
import '../widgets/choice_cards.dart';
import '../widgets/common.dart';
import 'episode_screen.dart';

/// "story" türü diziler (ör. The Ex App): izle → A/B oy ver. Sığınak/oyun yok.

void openStorySeries(BuildContext context, Series s) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => StorySeriesScreen(series: s)));
}

void openStoryEpisode(BuildContext context, Series s, SeriesEpisode ep, {String? heroTag}) {
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: Motion.of(context, Motion.slow),
    reverseTransitionDuration: Motion.of(context, Motion.medium),
    pageBuilder: (_, __, ___) => PlayerScreen(
      titleTr: '${s.titleTr} · ${ep.titleTr}',
      titleEn: '${s.titleEn} · ${ep.titleEn}',
      media: EpisodeMedia(ep.videoUrl, ep.srtEn, ep.srtTr),
      heroTag: heroTag,
      coverUrl: s.coverUrl,
      decision: (_) => StoryDecisionLayer(episode: ep),
    ),
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Motion.curve), child: child),
  ));
}

/// Vitrin'deki dizi kartı (izlenebilir).
class StorySeriesCard extends StatelessWidget {
  final Series series;
  const StorySeriesCard({super.key, required this.series});
  @override
  Widget build(BuildContext context) {
    final n = seriesRepo.episodes[series.id]?.length ?? 0;
    return Semantics(
      button: true,
      label: series.title,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.card),
        child: Material(
          color: Palette.concreteLight,
          child: InkWell(
            onTap: () => openStorySeries(context, series),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(fit: StackFit.expand, children: [
                Hero(
                  tag: 'cover-story-${series.id}',
                  child: series.coverUrl == null ? BdPlaceholder(label: series.title, color: Palette.rust) : BdNetImage(series.coverUrl!, placeholder: series.title, color: Palette.rust),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xE6151413)], stops: [0.35, 1]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    BdBadge(lang.tn('episodes_n', n), color: Palette.ochre, filled: true, icon: Icons.play_arrow_rounded),
                    const Spacer(),
                    Text(series.title, style: TextStyles.title.copyWith(fontSize: 20, shadows: const [Shadow(blurRadius: 10)])),
                    if (series.logline.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(series.logline, style: TextStyles.bodyDim.copyWith(fontSize: 12, color: Palette.paper), maxLines: 3, overflow: TextOverflow.ellipsis),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dizi sayfası (story): kapak, logline, bölüm listesi.
class StorySeriesScreen extends StatelessWidget {
  final Series series;
  const StorySeriesScreen({super.key, required this.series});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: GrainBackground(
        child: ListenableBuilder(
          listenable: Listenable.merge([seriesRepo, lang]),
          builder: (context, _) {
            final eps = seriesRepo.episodes[series.id] ?? const <SeriesEpisode>[];
            return ListView(padding: EdgeInsets.zero, children: [
              SizedBox(
                height: 360 + top,
                child: Stack(fit: StackFit.expand, children: [
                  Hero(
                    tag: 'cover-story-${series.id}',
                    child: series.coverUrl == null ? BdPlaceholder(label: series.title, color: Palette.rust) : BdNetImage(series.coverUrl!, placeholder: series.title, color: Palette.rust),
                  ),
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
                  Positioned(
                    top: top + 4,
                    left: 4,
                    child: IconButton(
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      icon: const Icon(Icons.arrow_back, color: Palette.paper),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Positioned(top: top + 4, right: 12, child: const LangToggle()),
                  Positioned(left: 16, right: 16, bottom: 10, child: Text(series.title, style: TextStyles.display)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (series.logline.isNotEmpty) Text(series.logline, style: TextStyles.body),
                  const SizedBox(height: 22),
                  SectionLabel(lang.t('episode_list')),
                  if (eps.isEmpty) Text(lang.t('no_episodes'), style: TextStyles.bodyDim),
                  for (final ep in eps) ...[
                    _StoryEpisodeTile(series: series, ep: ep),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _StoryEpisodeTile extends StatelessWidget {
  final Series series;
  final SeriesEpisode ep;
  const _StoryEpisodeTile({required this.series, required this.ep});
  @override
  Widget build(BuildContext context) {
    final voted = seriesRepo.votes[ep.id];
    final playable = ep.videoUrl != null;
    final color = voted != null ? Palette.oliveLight : Palette.ochre;
    return Opacity(
      opacity: playable ? 1 : 0.55,
      child: BdCard(
        padding: const EdgeInsets.all(12),
        onTap: playable ? () => openStoryEpisode(context, series, ep) : null,
        child: Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(lang.up(lang.t('ep_short')), style: TextStyles.label.copyWith(fontSize: 9, color: color)),
              Text('${ep.epNo}', style: TextStyles.title.copyWith(fontSize: 22, color: color)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ep.title, style: TextStyles.heading.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: [
                if (voted != null) BdBadge('${lang.t('your_choice')}: $voted', color: Palette.option(voted)) else BdBadge(lang.t('new_ep'), color: Palette.ochre, icon: Icons.fiber_new),
              ]),
            ]),
          ),
          Icon(playable ? Icons.play_circle_fill : Icons.lock, color: playable ? color : Palette.paperDim, size: 30),
        ]),
      ),
    );
  }
}

/// Story dizilerinde bölüm sonu oyu. Sonuç kartı yok; oy kaydedilir, sonraki bölümü etkiler.
class StoryDecisionLayer extends StatefulWidget {
  final SeriesEpisode episode;
  const StoryDecisionLayer({super.key, required this.episode});
  @override
  State<StoryDecisionLayer> createState() => _StoryDecisionLayerState();
}

class _StoryDecisionLayerState extends State<StoryDecisionLayer> {
  String? _picking;
  bool _saved = false;

  Future<void> _pick(String key) async {
    setState(() => _picking = key);
    final err = await seriesRepo.vote(widget.episode, key);
    if (!mounted) return;
    if (err != null) {
      setState(() => _picking = null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([seriesRepo, lang]),
      builder: (context, _) {
        final ep = widget.episode;
        final chosen = seriesRepo.votes[ep.id];
        final canChoose = chosen == null && ep.options.isNotEmpty;
        return Stack(fit: StackFit.expand, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 0.72),
            duration: Motion.of(context, Motion.slow),
            builder: (_, v, __) => ColoredBox(color: Colors.black.withValues(alpha: v)),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Reveal(child: Text(
                      _saved ? lang.t('vote_saved') : (ep.question ?? (canChoose ? lang.t('choose') : lang.t('chosen'))),
                      textAlign: TextAlign.center,
                      style: TextStyles.title.copyWith(fontSize: 26),
                    )),
                    if (_saved) ...[
                      const SizedBox(height: 6),
                      Text(lang.t('vote_saved_d'), textAlign: TextAlign.center, style: TextStyles.bodyDim),
                    ],
                    const SizedBox(height: 18),
                    for (final (i, o) in ep.options.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      Reveal(
                        delayMs: 90 * (i + 1),
                        child: ChoiceCardView(
                          letter: o.key,
                          label: o.label,
                          blurb: o.blurb,
                          chosenKey: chosen ?? _picking,
                          locked: chosen != null,
                          busy: _picking == o.key && chosen == null,
                          onTap: canChoose && _picking == null ? () => _pick(o.key) : null,
                        ),
                      ),
                    ],
                    if (!canChoose) ...[
                      const SizedBox(height: 16),
                      PrimaryButton(lang.t('continue'), icon: Icons.arrow_forward, onPressed: () => Navigator.of(context).pop()),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
