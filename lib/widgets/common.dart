import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../i18n.dart';
import '../music.dart';
import '../theme.dart';

/// Hafif kâğıt grenü + beton gradyanı. Asset gerekmez.
class GrainBackground extends StatelessWidget {
  final Widget child;
  /// 0–1: günler geçtikçe koyulaşan tema (bkz. [Gloom]). Kenarlarda karanlık hâle de ekler.
  final double gloom;
  const GrainBackground({super.key, required this.child, this.gloom = 0});
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: Gloom.background(gloom),
          stops: const [0, 0.45, 1],
        ),
      ),
      child: CustomPaint(
        painter: const _GrainPainter(),
        child: gloom <= 0.01
            ? child
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.15,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.62 * gloom)],
                    stops: const [0.5, 1],
                  ),
                ),
                child: child,
              ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(7);
    final light = Paint()..color = Palette.paper.withValues(alpha: 0.035);
    final dark = Paint()..color = Colors.black.withValues(alpha: 0.08);
    final n = (size.width * size.height / 260).clamp(0, 9000).toInt();
    for (var i = 0; i < n; i++) {
      final o = Offset(r.nextDouble() * size.width, r.nextDouble() * size.height);
      canvas.drawCircle(o, r.nextDouble() * 0.9 + 0.3, i.isEven ? light : dark);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Görsel yoksa çökmez: harfli, renkli yer tutucu gösterir.
class BdImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final String placeholder;
  final Color color;
  final Alignment alignment;
  const BdImage(this.path, {super.key, this.fit = BoxFit.cover, this.placeholder = '', this.color = Palette.olive, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      path,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, __, ___) => BdPlaceholder(label: placeholder, color: color),
    );
    final f = Gloom.filter(Gloom.of(context));
    return f == null ? img : ColorFiltered(colorFilter: f, child: img);
  }
}

/// Ağ görseli: yüklenirken ve hata olursa yer tutucu gösterir (çökmez).
class BdNetImage extends StatelessWidget {
  final String url;
  final String placeholder;
  final Color color;
  final Alignment alignment;
  const BdNetImage(this.url, {super.key, this.placeholder = '', this.color = Palette.olive, this.alignment = Alignment.center});
  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      alignment: alignment,
      loadingBuilder: (_, child, p) => p == null ? child : BdPlaceholder(label: placeholder, color: color),
      errorBuilder: (_, __, ___) => BdPlaceholder(label: placeholder, color: color),
    );
  }
}

class BdPlaceholder extends StatelessWidget {
  final String label;
  final Color color;
  const BdPlaceholder({super.key, this.label = '', this.color = Palette.olive});
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Palette.concreteDark, 0.6)!],
        ),
      ),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(label.isEmpty ? '' : label.characters.first.toUpperCase(),
                style: TextStyles.display.copyWith(color: Palette.paper.withValues(alpha: 0.85))),
          ),
        ),
      ),
    );
  }
}

/// Ortak kart: yuvarlak köşe, ince çerçeve, isteğe bağlı dokunma.
class BdCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final Color? borderColor;
  const BdCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Palette.concreteLight, this.onTap, this.borderColor});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.card),
      side: BorderSide(color: borderColor ?? Palette.paper.withValues(alpha: 0.07)),
    );
    return Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Küçük rozet (durum, etiket).
class BdBadge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool filled;
  const BdBadge(this.text, {super.key, this.color = Palette.ochre, this.icon, this.filled = false});
  @override
  Widget build(BuildContext context) {
    final fg = filled ? (color.computeLuminance() > 0.4 ? Palette.ink : Palette.paper) : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.chip),
        border: filled ? null : Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
        Text(lang.up(text), style: TextStyles.label.copyWith(color: fg, fontSize: 11)),
      ]),
    );
  }
}

/// Akıl sağlığı çubuğu, bant rengiyle.
class SanityBar extends StatelessWidget {
  final int value;
  final String band;
  const SanityBar({super.key, required this.value, required this.band});
  @override
  Widget build(BuildContext context) {
    final c = Palette.band(band);
    return Semantics(
      label: '${lang.t('sanity')} $value, ${lang.t('band_$band')}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(lang.t('band_$band'), style: TextStyles.label.copyWith(color: c)),
          const Spacer(),
          Text('$value', style: TextStyles.label.copyWith(color: c)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (value / 100).clamp(0, 1).toDouble()),
            duration: Motion.of(context, Motion.slow),
            curve: Motion.curve,
            builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 6, color: c, backgroundColor: Palette.concreteDark),
          ),
        ),
      ]),
    );
  }
}

/// Birincil düğme (dolgun). Yükseklik en az 52 px.
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool busy;
  const PrimaryButton(this.label, {super.key, this.icon, this.onPressed, this.color = Palette.ochre, this.busy = false});
  @override
  Widget build(BuildContext context) {
    final fg = color.computeLuminance() > 0.4 ? Palette.ink : Palette.paper;
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: fg,
          disabledBackgroundColor: Palette.concreteDark,
          disabledForegroundColor: Palette.paperDim,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: TextStyles.button,
        ),
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ]),
      ),
    );
  }
}

/// İkincil düğme (çerçeveli).
class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  const SecondaryButton(this.label, {super.key, this.icon, this.onPressed, this.color = Palette.paper});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: TextStyles.button.copyWith(fontSize: 15),
        ),
        onPressed: onPressed,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Köşedeki TR/EN düğmesi (48 px dokunma alanı).
/// Arka plan müziğini aç/kapa.
class MusicToggle extends StatelessWidget {
  const MusicToggle({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: music,
        builder: (_, __) => IconButton(
          icon: Icon(music.on ? Icons.music_note : Icons.music_off_outlined),
          tooltip: music.on ? lang.pick('Müziği kapat', 'Music off') : lang.pick('Müziği aç', 'Music on'),
          onPressed: music.toggle,
        ),
      );
}

class LangToggle extends StatelessWidget {
  const LangToggle({super.key});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: lang.tr ? 'Switch to English' : 'Türkçeye geç',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => lang.value = lang.tr ? 'en' : 'tr',
        child: SizedBox(
          height: kMinTap,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(20), border: Border.all(color: Palette.paper.withValues(alpha: 0.2))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('TR', style: TextStyles.label.copyWith(color: lang.tr ? Palette.ochre : Palette.paperDim)),
                Text(' / ', style: TextStyles.label),
                Text('EN', style: TextStyles.label.copyWith(color: lang.tr ? Palette.paperDim : Palette.ochre)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bölüm başlığı (büyük harf etiket).
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(lang.up(text), style: TextStyles.label),
      );
}

/// Alttan yükselip yerine oturan giriş animasyonu (azaltılmış harekette yok).
class Reveal extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const Reveal({super.key, required this.child, this.delayMs = 0});
  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delayMs),
      curve: Interval(delayMs / (420 + delayMs), 1, curve: Motion.curve),
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: c)),
      child: child,
    );
  }
}
