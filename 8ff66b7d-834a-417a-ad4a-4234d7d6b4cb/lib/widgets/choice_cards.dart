import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import 'common.dart';
import 'result_card.dart';

/// Karar anı: video bitince ekran kararır, alttan iki kart yükselir.
/// A her yerde okr, B pas; ayrım harfle de yapılır. Seçim mevcut `choose` çağrısıyla gider.
class DecisionLayer extends StatefulWidget {
  final Episode episode;
  const DecisionLayer({super.key, required this.episode});
  @override
  State<DecisionLayer> createState() => _DecisionLayerState();
}

class _DecisionLayerState extends State<DecisionLayer> {
  String? _picking;

  Future<void> _pick(String key) async {
    setState(() => _picking = key);
    final r = await api.choose(key);
    if (!mounted) return;
    if (r == null) {
      setState(() => _picking = null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(api.error ?? 'error')));
      return;
    }
    await showResultCard(context, r, day: widget.episode.dayNo);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return ListenableBuilder(
      listenable: api,
      builder: (context, _) {
        final s = api.state;
        final ev = api.events[widget.episode.eventId];
        final chosen = api.choices[widget.episode.dayNo];
        final canChoose = s != null && ev != null && widget.episode.dayNo == s.day && !s.choseToday && chosen == null;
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
                    _Rise(index: 0, reduced: reduced, child: Text(
                      canChoose ? lang.t('choose') : lang.t('chosen'),
                      textAlign: TextAlign.center,
                      style: TextStyles.title.copyWith(fontSize: 26),
                    )),
                    if (ev != null) ...[
                      const SizedBox(height: 6),
                      _Rise(index: 0, reduced: reduced, child: Text(lang.pick(ev.titleTr, ev.titleEn), textAlign: TextAlign.center, style: TextStyles.bodyDim)),
                    ],
                    const SizedBox(height: 18),
                    if (ev != null)
                      for (final (i, o) in ev.options.indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _Rise(
                          index: i + 1,
                          reduced: reduced,
                          child: _ChoiceCard(
                            event: ev,
                            option: o,
                            state: s,
                            chosenKey: chosen ?? _picking,
                            locked: chosen != null,
                            busy: _picking == o.key && chosen == null,
                            onTap: canChoose && _picking == null ? () => _pick(o.key) : null,
                          ),
                        ),
                      ],
                    if (!canChoose) ...[
                      const SizedBox(height: 16),
                      _Rise(index: 3, reduced: reduced, child: PrimaryButton(lang.t('continue'), icon: Icons.arrow_forward, onPressed: () => Navigator.of(context).pop())),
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

/// Alttan yükselme (sırayla).
class _Rise extends StatelessWidget {
  final int index;
  final bool reduced;
  final Widget child;
  const _Rise({required this.index, required this.reduced, required this.child});
  @override
  Widget build(BuildContext context) {
    if (reduced) return child;
    final delay = index * 90;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 460 + delay),
      curve: Interval(delay / (460 + delay), 1, curve: Motion.spring),
      builder: (_, t, c) => Opacity(opacity: t.clamp(0, 1), child: Transform.translate(offset: Offset(0, 80 * (1 - t)), child: c)),
      child: child,
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final GameEvent event;
  final EventOption option;
  final GameState? state;
  final String? chosenKey;
  final bool locked, busy;
  final VoidCallback? onTap;
  const _ChoiceCard({required this.event, required this.option, required this.state, required this.chosenKey, required this.locked, required this.busy, this.onTap});

  @override
  Widget build(BuildContext context) {
    final need = option.requires?['has_item'] as String?;
    return ChoiceCardView(
      letter: option.key,
      label: lang.pick(option.labelTr, option.labelEn),
      blurb: optionBlurbs[event.id]?[option.key]?.v,
      missing: need != null && (state?.count(need) ?? 0) == 0 && !locked,
      chosenKey: chosenKey,
      locked: locked,
      busy: busy,
      onTap: onTap,
    );
  }
}

/// A/B kartının görünümü — Bunker ve diğer diziler ortak kullanır.
class ChoiceCardView extends StatelessWidget {
  final String letter, label;
  final String? blurb, chosenKey;
  final bool missing, locked, busy;
  final VoidCallback? onTap;
  const ChoiceCardView({super.key, required this.letter, required this.label, this.blurb, this.chosenKey, this.missing = false, this.locked = false, this.busy = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final key = letter;
    final color = Palette.option(key);
    final fg = Palette.onOption(key);
    final isChosen = chosenKey == key;
    final faded = chosenKey != null && !isChosen;
    final dur = Motion.of(context, Motion.medium);

    return AnimatedScale(
      scale: isChosen && !locked ? 1.04 : (faded ? 0.96 : 1),
      duration: dur,
      curve: Motion.spring,
      child: AnimatedOpacity(
        opacity: faded ? 0.3 : (missing ? 0.5 : 1),
        duration: dur,
        child: Semantics(
          button: onTap != null && !missing,
          label: '${lang.t('choose')} $key: $label',
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            elevation: isChosen ? 12 : 4,
            shadowColor: color.withValues(alpha: 0.6),
            child: InkWell(
              onTap: missing ? null : onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 104),
                child: Stack(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: fg, width: 2.5)),
                        alignment: Alignment.center,
                        child: busy
                            ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
                            : Text(key, style: TextStyles.display.copyWith(color: fg, fontSize: 30)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(label, style: TextStyles.heading.copyWith(color: fg, fontSize: 19)),
                          if (blurb != null) ...[
                            const SizedBox(height: 4),
                            Text(blurb!, style: TextStyles.body.copyWith(color: fg.withValues(alpha: 0.85), fontSize: 13.5, height: 1.35)),
                          ],
                          if (locked && isChosen) ...[
                            const SizedBox(height: 10),
                            _Stamp(color: fg),
                          ],
                          if (missing) ...[
                            const SizedBox(height: 6),
                            Row(children: [
                              Icon(Icons.block, size: 14, color: fg),
                              const SizedBox(width: 4),
                              Text(lang.t('unavailable'), style: TextStyles.label.copyWith(color: fg)),
                            ]),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seçilen tarafın damgası.
class _Stamp extends StatelessWidget {
  final Color color;
  const _Stamp({required this.color});
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -8 * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(border: Border.all(color: color, width: 2), borderRadius: BorderRadius.circular(6)),
        child: Text(lang.up(lang.t('your_choice')), style: TextStyles.label.copyWith(color: color, fontSize: 11)),
      ),
    );
  }
}
