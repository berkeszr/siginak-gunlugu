import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'engine.dart';
import 'events.dart';
import 'premium.dart';
import 'ui_common.dart';

/// Demo sonu (Gün [Premium.paywallDay] gecesi) çıkan yumuşak paywall. Kayıt silinmez; "Şimdilik değil" ana ekrana döner.
/// Kilit açılırsa `true` ile kapanır.
class PaywallScreen extends StatefulWidget {
  final Game g;
  const PaywallScreen({super.key, required this.g});

  static Future<bool> open(BuildContext context, Game g) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => PaywallScreen(g: g))) ?? false;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _busy = false;

  /// Yarım kalan bir hikâye zinciri varsa onun adı (merak unsuru).
  T? _teaser() {
    final s = widget.g.s;
    for (final p in s.pending) {
      if (p['kind'] == 'chain') return events[p['event']]?.title;
    }
    for (final f in (s.flags['forced'] as List? ?? const [])) {
      final id = f is Map ? f['id'] : f;
      final t = events[id]?.title;
      if (t != null) return t;
    }
    return null;
  }

  Future<void> _buy() async {
    setState(() => _busy = true);
    final ok = await premium.purchase();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop(true);
  }

  Future<void> _restore() async {
    final ok = await premium.restore();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lang.pick('Geri yüklenecek bir satın alma bulunamadı.', 'No purchase found to restore.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.g.s;
    final alive = s.chars.values.where((c) => c.alive).map((c) => nameOf(c.id).v).toList();
    final teaser = _teaser();
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: GrainBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(padding: EdgeInsets.zero, children: [
              SizedBox(
                height: 230 + top,
                child: Stack(fit: StackFit.expand, children: [
                  BdImage(Images.cover, alignment: const Alignment(0, -0.5)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000), Color(0xFF2B2A27)], stops: [0, 0.35, 1]),
                    ),
                  ),
                  Positioned(
                    top: top + 4,
                    left: 4,
                    child: IconButton(icon: const Icon(Icons.close), tooltip: lang.pick('Kapat', 'Close'), onPressed: () => Navigator.of(context).pop(false)),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(lang.up(lang.pick('Hikâye devam ediyor', 'The story goes on')), style: TextStyles.display.copyWith(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    lang.pick('Aydın ailesi ${s.day} gün dayandı. Yirmiye daha ${Game.lastDay - s.day} gün var.', 'The Aydıns have lasted ${s.day} days. ${Game.lastDay - s.day} more to go.'),
                    style: TextStyles.body.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 14),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    BdBadge(lang.pick('Hayatta: ${alive.join(', ')}', 'Alive: ${alive.join(', ')}'), icon: Icons.favorite, color: Palette.oliveLight),
                    if ((s.flags['rescue'] as int? ?? 0) > 0) BdBadge(lang.pick('Kurtarma bilgisi: ${s.flags['rescue']}', 'Rescue leads: ${s.flags['rescue']}'), icon: Icons.radio, color: Palette.ochre),
                  ]),
                  if (teaser != null) ...[
                    const SizedBox(height: 14),
                    BdCard(
                      borderColor: Palette.ochre,
                      child: Row(children: [
                        const Icon(Icons.hourglass_top, color: Palette.ochre),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(lang.pick('Yarım kalan bir hikâye var: "${teaser.tr}"', 'An unfinished story: "${teaser.en}"'), style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 18),
                  for (final (icon, tr, en) in const [
                    (Icons.calendar_month, '20. güne kadar oyna', 'Play all the way to day 20'),
                    (Icons.auto_stories, '20 günlük hikâye, 80+ akşam olayı', 'A 20-day story, 80+ evening events'),
                    (Icons.flag, '10 farklı son', '10 different endings'),
                    (Icons.block, 'Reklam yok, abonelik yok: tek seferlik ödeme', 'No ads, no subscription: pay once'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Icon(icon, color: Palette.ochre, size: 22),
                        const SizedBox(width: 12),
                        Expanded(child: Text(lang.pick(tr, en), style: TextStyles.body)),
                      ]),
                    ),
                  const SizedBox(height: 14),
                  PrimaryButton(lang.pick('Tam sürümü aç', 'Unlock the full game'), icon: Icons.lock_open, busy: _busy, onPressed: _busy ? null : _buy),
                  if (Premium.testMode) ...[
                    const SizedBox(height: 6),
                    Text(
                      lang.pick('Test sürümü: ödeme alınmaz. Gerçek fiyat App Store\'da gösterilecek.', 'Test build: no payment is taken. The real price will show on the App Store.'),
                      style: TextStyles.bodyDim.copyWith(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 10),
                  SecondaryButton(lang.pick('Satın alımı geri yükle', 'Restore purchase'), icon: Icons.restore, onPressed: _restore),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(lang.pick('Şimdilik değil (kaydın korunur)', 'Not now (your save is kept)'), style: TextStyles.bodyDim),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
