import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'premium.dart';

/// İlk açılışta bir kez gösterilen 3 karelik tanıtım. Hesap açma yok.
class OnboardingScreen extends StatefulWidget {
  /// true ise ana ekrandan yeniden açılmıştır: bitince geri döner, ipuçlarını sıfırlar.
  final bool replay;
  const OnboardingScreen({super.key, this.replay = false});

  static Future<void> replayFrom(BuildContext context) {
    premium.resetTips();
    return Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OnboardingScreen(replay: true)));
  }
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  static const _pages = [
    (
      'cover',
      Txt('Gri Ateş', 'Grey Fever'),
      Txt('Sıradan bir salı akşamı bütün telefonlar aynı anda öttü. Havaya bir virüs karıştı. Dışarısı en az yirmi gün tehlikeli.',
          'One ordinary Tuesday every phone went off at once. A virus is in the air. Outside will be deadly for at least twenty days.'),
    ),
    (
      'bunker',
      Txt('Dedenin sığınağı', 'Grandpa\'s bunker'),
      Txt('Herkesin dalga geçtiği bahçe sığınağı artık tek umut. Aydın ailesi son dakikalarda kapabildikleriyle aşağı iniyor.',
          'The garden bunker everyone mocked is now the only hope. The Aydın family goes down with whatever they can grab.'),
    ),
    (
      'family',
      Txt('Her gün bir karar', 'Every day, a choice'),
      Txt('Yemeği paylaştır, kapıyı çalana karar ver, birini dışarı gönder. Her seçimin bir sonucu var, bazen günler sonra. Aileyi yirmi gün hem hayatta hem aklı başında tut.',
          'Share the food, decide who gets in, send someone out. Every choice has a consequence, sometimes days later. Keep the family alive, and sane, for twenty days.'),
    ),
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _pc.nextPage(duration: Motion.of(context, Motion.medium), curve: Motion.curve);
    } else {
      _finish();
    }
  }

  void _finish() {
    if (widget.replay) {
      Navigator.of(context).maybePop();
    } else {
      premium.finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GrainBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(children: [
                    TextButton(onPressed: _finish, child: Text(lang.pick('Atla', 'Skip'), style: TextStyles.bodyDim)),
                    const Spacer(),
                    const LangToggle(),
                  ]),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      final (img, title, text) = _pages[i];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Radii.card),
                              child: img == 'family' ? const _FamilyCollage() : BdImage(img == 'cover' ? Images.cover : Images.bunker, alignment: const Alignment(0, -0.4)),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(lang.up(title.v), style: TextStyles.display.copyWith(fontSize: 28)),
                          const SizedBox(height: 10),
                          Text(text.v, style: TextStyles.body.copyWith(fontSize: 16)),
                          const SizedBox(height: 8),
                        ]),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: Motion.of(context, Motion.fast),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(color: i == _page ? Palette.ochre : Palette.concreteLight, borderRadius: BorderRadius.circular(4)),
                        ),
                    ]),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      _page < _pages.length - 1 ? lang.pick('İleri', 'Next') : lang.pick('Sığınağa in', 'Go down'),
                      icon: _page < _pages.length - 1 ? Icons.arrow_forward : Icons.south,
                      onPressed: _next,
                    ),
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

class _FamilyCollage extends StatelessWidget {
  const _FamilyCollage();
  @override
  Widget build(BuildContext context) {
    Widget cell(String id) => Expanded(child: BdImage(Images.character(id), alignment: const Alignment(0, -0.6)));
    // Alanı tamamen doldurur (2×2), boşluk kalmaz
    return Column(children: [
      Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cell('kemal'), const SizedBox(width: 4), cell('selin')])),
      const SizedBox(height: 4),
      Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cell('defne'), const SizedBox(width: 4), cell('can')])),
    ]);
  }
}

/// İlk oyunda her aşamada bir kez çıkan ipucu kartı.
class TipBanner extends StatelessWidget {
  final String id;
  final Txt text;
  const TipBanner(this.id, this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: premium,
      builder: (context, _) {
        if (premium.tipSeen(id)) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            decoration: BoxDecoration(
              color: Palette.ochre.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Radii.card),
              border: Border.all(color: Palette.ochre.withValues(alpha: 0.6)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.lightbulb_outline, color: Palette.ochre, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(text.v, style: TextStyles.body.copyWith(fontSize: 14))),
              ]),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => premium.seeTip(id), child: Text(lang.pick('Anladım', 'Got it'), style: TextStyles.button.copyWith(color: Palette.ochre, fontSize: 14))),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class Tips {
  static const scavenge = Txt(
    'Bütün odalardan toplam 10 eşya taşıyabilirsin; sağ üstteki sayaç kaç tane aldığını gösterir. Gaz maskesini unutma: maskesiz keşfe çıkan çoğu zaman hasta döner.',
    'You can carry 10 things in total from all rooms; the counter at the top right shows how many you have. Don\'t forget the gas mask: scavenging without it often ends in fever.',
  );
  static const morning = Txt(
    'Yemek ve su önerisi hazır. 3 gün susuz ya da 4 gün aç kalan kişinin sağlığı düşer. Değiştirmek için çatal ve damla ikonlarına dokun.',
    'Food and water are pre-suggested. Three days without water or four without food and health drops. Tap the fork and drop icons to change it.',
  );
  static const event = Txt(
    'Kilitli seçenekler hangi eşyanın gerektiğini gösterir. Bazı seçimlerin sonucu günler sonra geri döner.',
    'Locked options show which item they need. Some choices come back to you days later.',
  );
  static const evening = Txt(
    'Akşam aileyle ilgilen: moral eşyası kullan, hastaları tedavi et, birini keşfe gönder. Hazır olunca "Günü bitir".',
    'In the evening look after the family: use a morale item, treat the sick, send someone out. When ready, "End the day".',
  );
}
