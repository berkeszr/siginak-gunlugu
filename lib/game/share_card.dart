import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../i18n.dart';
import '../share_image.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'engine.dart';
import 'texts.dart';
import 'ui_common.dart';

const _site = 'berkeszr.github.io/siginak-gunlugu';

/// Oyun sonu paylaşma kartı: 1080×1920 PNG (hikâye boyutu), önizleme + paylaş.
class ShareCardDialog extends StatefulWidget {
  final Game g;
  final String image;
  const ShareCardDialog(this.g, this.image, {super.key});

  static Future<void> open(BuildContext context, Game g, String image) => showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.8),
        builder: (_) => ShareCardDialog(g, image),
      );

  @override
  State<ShareCardDialog> createState() => _ShareCardDialogState();
}

class _ShareCardDialogState extends State<ShareCardDialog> {
  final _key = GlobalKey();
  Uint8List? _png;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_png == null) _capture();
  }

  /// Görsel, düğmeye basılmadan hazırlanır: iPhone paylaşma menüsünü yalnızca dokunuş anında açar.
  Future<void> _capture() async {
    await precacheImage(AssetImage(widget.image), context);
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    if (mounted && data != null) setState(() => _png = data.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final e = endings[g.s.ending] ?? endings['silence']!;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Flexible(
            child: FittedBox(
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: RepaintBoundary(key: _key, child: _Card(g, e, widget.image))),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(lang.pick('Paylaş', 'Share'), icon: Icons.ios_share, busy: _png == null, onPressed: _png == null
              ? null
              : () => shareImage(
                    _png!,
                    'hold-the-hatch.png',
                    lang.pick('Hold the Hatch: ${g.s.day} gün, son: ${e.title.tr}. Sen ne yapardın? https://$_site/', 'Hold the Hatch: ${g.s.day} days, ending: ${e.title.en}. What would you do? https://$_site/'),
                  )),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: SecondaryButton(lang.pick('Kapat', 'Close'), onPressed: () => Navigator.pop(context))),
        ]),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Game g;
  final Ending e;
  final String image;
  const _Card(this.g, this.e, this.image);

  @override
  Widget build(BuildContext context) {
    final members = g.members;
    final alive = members.where((c) => c.alive).length;
    Widget stat(String big, String small) => Expanded(
          child: Column(children: [
            Text(big, style: TextStyles.display.copyWith(fontSize: 30, color: Palette.paper)),
            const SizedBox(height: 2),
            Text(small, textAlign: TextAlign.center, style: TextStyles.bodyDim.copyWith(fontSize: 12)),
          ]),
        );
    return Material(
      color: const Color(0xFF1E1D1B),
      child: SizedBox(
        width: 360,
        height: 640,
        child: Column(children: [
          SizedBox(
            height: 300,
            width: 360,
            child: Stack(fit: StackFit.expand, children: [
              BdImage(image),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000), Color(0xFF1E1D1B)], stops: [0, 0.45, 1]))),
              Positioned(top: 22, left: 0, right: 0, child: Text('Hold the Hatch', textAlign: TextAlign.center, style: TextStyles.display.copyWith(fontSize: 26))),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 26),
              child: Column(children: [
                Text(lang.up(lang.pick('Benim sonum', 'My ending')), style: TextStyles.label.copyWith(color: Palette.paperDim)),
                const SizedBox(height: 8),
                FittedBox(child: Text(e.title.v, style: TextStyles.display.copyWith(fontSize: 36, color: Palette.ochre))),
                const SizedBox(height: 22),
                Row(children: [
                  stat('${g.s.day}/${Game.lastDay}', lang.pick('gün', 'days')),
                  stat('$alive/${members.length}', lang.pick('hayatta', 'survived')),
                ]),
                if (g.hard) ...[
                  const SizedBox(height: 10),
                  Text(lang.pick('Zor mod', 'Hard mode'), style: TextStyles.body.copyWith(color: Palette.rust, fontWeight: FontWeight.w800)),
                ],
                const Spacer(),
                Text(lang.pick('Sen ne yapardın?', 'What would you do?'), style: TextStyles.title.copyWith(fontSize: 20)),
                const SizedBox(height: 6),
                Text(_site, style: TextStyles.body.copyWith(fontSize: 14, color: Palette.ochre, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
