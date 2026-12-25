import 'package:flutter/material.dart';
import '../costs.dart';
import '../game/events.dart';
import '../game/story.dart';
import '../game/ui_common.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Bölüm başına ölçülen yapım maliyeti (Higgsfield kredisi). Sayılar üretim kaydından gelir (lib/costs.dart).
class CostScreen extends StatelessWidget {
  const CostScreen({super.key});

  static String _n(double x) => lang.tr ? x.toStringAsFixed(2).replaceAll('.', ',') : x.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GrainBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListenableBuilder(listenable: lang, builder: (context, _) => _body(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final most = episodeCosts.values.map((c) => c.$3).reduce((a, b) => a > b ? a : b);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      const Row(children: [BackButton(), Spacer(), LangToggle()]),
      const SizedBox(height: 4),
      Text(lang.pick('Bölümlerin maliyeti', 'What the episodes cost'), style: TextStyles.display.copyWith(fontSize: 30)),
      const SizedBox(height: 16),
      BdCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lang.pick('${_n(episodesTotal)} kredi', '${_n(episodesTotal)} credits'), style: TextStyles.display.copyWith(color: Palette.ochre)),
          const SizedBox(height: 6),
          Text(
            lang.pick('21 günün tamamı: bölümler, iki sürümlü günler ve sonuç klipleri. Gün başına ortalama ${_n(episodesTotal / 21)} kredi.',
                'All 21 days: episodes, two-version days and outcome clips. An average of ${_n(episodesTotal / 21)} credits a day.'),
            style: TextStyles.body,
          ),
        ]),
      ),
      const SizedBox(height: 20),
      SectionLabel(lang.pick('Gün gün', 'Day by day')),
      for (final e in episodeCosts.entries) _row(context, e.key, e.value, most),
      const SizedBox(height: 12),
      Text(
        lang.pick(
            'Kredi, görselleri ve sesleri ürettiğimiz Higgsfield\'in birimi. Her kare 0,50 kredi; seslendirme metnin uzunluğuna göre değişir. Kurgu, efekt ve altyazı kredi harcamadı.\n\n'
            'Toplama Gün 0 ve 1\'in sonradan düzeltilmesi de dahil (${_n(episodeFixCost.$3)} kredi). Gün 0\'ın ilk 20 karesinin kredisi kaydedilmediği için burada yok. Oyunun kendi görselleri, müzik ve tanıtım filmi de ayrı.',
            'Credits are the unit of Higgsfield, where we made the pictures and voices. Each frame is 0.50 credits; voices depend on the length of the script. Editing, effects and subtitles used no credits.\n\n'
            'The total includes a later fix to Days 0 and 1 (${_n(episodeFixCost.$3)} credits). The first 20 frames of Day 0 were not logged, so they are missing here. The game\'s own pictures, music and the trailer are separate.'),
        style: TextStyles.bodyDim,
      ),
    ]);
  }

  Widget _row(BuildContext context, int d, (int, double, double) c, double most) {
    final title = d == 0 ? lang.pick('Son dakikalar', 'The last minutes') : events[storyDays[d]]!.title.v;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Text('${lang.pick('Gün', 'Day')} $d · $title', style: TextStyles.body.copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(width: 10),
          Text(_n(c.$3), style: TextStyles.body.copyWith(fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(value: c.$3 / most, minHeight: 8, color: Palette.ochre, backgroundColor: Palette.concreteDark),
        ),
        const SizedBox(height: 4),
        Text(lang.pick('${c.$1} kare · seslendirme ${_n(c.$2)}', '${c.$1} frames · voices ${_n(c.$2)}'), style: TextStyles.bodyDim),
      ]),
    );
  }
}
