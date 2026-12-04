import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';

/// Sonuç kartı: ortada açılır, ters yüzünden çevrilir, sonucu Defne'nin günlüğü gibi daktiloyla yazar.
/// [day] günlük başlığındaki gün (verilmezse yeni durumun günü).
Future<void> showResultCard(BuildContext context, GameResult result, {int? day}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: lang.t('result'),
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: Motion.of(context, Motion.fast),
    pageBuilder: (_, __, ___) => ResultCard(result: result, day: day ?? result.state.day),
    transitionBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
  );
}

class ResultCard extends StatefulWidget {
  final GameResult result;
  final int day;
  const ResultCard({super.key, required this.result, required this.day});
  @override
  State<ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard> with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final Characters _full;
  int _shown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final text = widget.result.messages.map((m) => lang.pick(m.tr, m.en)).join('\n\n');
    _full = (text.isEmpty ? '—' : text).characters;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Motion.reduced(context)) {
        _flip.value = 1;
        setState(() => _shown = _full.length);
      } else {
        _flip.forward().whenComplete(_type);
      }
    });
  }

  void _type() {
    if (!mounted) return;
    _timer = Timer.periodic(const Duration(milliseconds: 24), (t) {
      if (!mounted || _shown >= _full.length) return t.cancel();
      setState(() => _shown++);
    });
  }

  void _completeAll() {
    _timer?.cancel();
    _flip.value = 1;
    setState(() => _shown = _full.length);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _shown >= _full.length;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: AnimatedBuilder(
            animation: _flip,
            builder: (context, _) {
              // Dönüş bitince düz kart: dokunma testi dönüşüm matrisine takılmasın.
              if (_flip.value >= 1) return _front(done);
              final t = Curves.easeOutCubic.transform(_flip.value);
              final angle = (1 - t) * math.pi;
              final showBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: const _CardBack())
                    : _front(done),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _front(bool done) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: done ? null : _completeAll,
        child: Container(
          decoration: BoxDecoration(
            color: Palette.paper,
            borderRadius: BorderRadius.circular(Radii.card),
            boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 12))],
          ),
          child: CustomPaint(
            painter: const _RuledPaper(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 22, 22, 18),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(lang.up(lang.tn('diary_title', widget.day)), style: TextStyles.label.copyWith(color: Palette.rust)),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 90),
                  child: Semantics(
                    liveRegion: true,
                    label: _full.toString(),
                    child: ExcludeSemantics(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: _full.take(_shown).toString()),
                        if (!done) const TextSpan(text: '▍', style: TextStyle(color: Palette.rust)),
                      ]), style: TextStyles.typewriter),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedOpacity(
                  opacity: done ? 1 : 0.0,
                  duration: Motion.of(context, Motion.fast),
                  child: done
                      ? SizedBox(
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Palette.ink,
                              foregroundColor: Palette.paper,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              textStyle: TextStyles.button,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(lang.t('continue')),
                          ),
                        )
                      : SizedBox(
                          height: 52,
                          child: Center(child: Text(lang.t('tap_to_skip'), style: TextStyles.bodyDim.copyWith(color: Palette.ink.withValues(alpha: 0.5), fontSize: 12))),
                        ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartın arka yüzü (çevrilmeden önce görünen).
class _CardBack extends StatelessWidget {
  const _CardBack();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: Palette.olive,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: Palette.paper.withValues(alpha: 0.25), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(lang.t('app_title'), style: TextStyles.title.copyWith(color: Palette.paper)),
    );
  }
}

/// Defter çizgileri + sol kenar boşluğu çizgisi.
class _RuledPaper extends CustomPainter {
  const _RuledPaper();
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF8FA3B8).withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (double y = 78; y < size.height - 70; y += 27) {
      canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), line);
    }
    canvas.drawLine(const Offset(16, 0), Offset(16, size.height), Paint()..color = Palette.rust.withValues(alpha: 0.35)..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
