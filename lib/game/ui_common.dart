import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../content.dart';
import '../widgets/common.dart';
import 'engine.dart';

extension TV on T {
  String get v => lang.pick(tr, en);
}

IconData itemIcon(String id) => switch (id) {
      'canned' || 'pasta' || 'cat_food' => Icons.restaurant,
      'water' => Icons.water_drop,
      'flashlight' => Icons.flashlight_on,
      'batteries' => Icons.battery_charging_full,
      'candles' || 'lighter' || 'matches' => Icons.local_fire_department,
      'radio' || 'radio_parts' => Icons.radio,
      'walkie' => Icons.settings_input_antenna,
      'gas_mask' || 'mask_filter' || 'hazmat_suit' => Icons.masks,
      'map' => Icons.map,
      'chess_set' => Icons.grid_on,
      'playing_cards' => Icons.style,
      'guitar' => Icons.music_note,
      'photo_album' => Icons.photo_album,
      'storybook' || 'magazine' || 'survival_guide' || 'diary' || 'grandpa_diary' => Icons.menu_book,
      'havuc' => Icons.cruelty_free,
      'bucket' => Icons.delete_outline,
      'blanket' => Icons.bed,
      'flare' => Icons.flare,
      _ => switch (items[id]?.cat) {
          'med' => Icons.medical_services,
          'tool' => Icons.build,
          'defense' => Icons.shield,
          'comfort' => Icons.extension,
          _ => Icons.inventory_2,
        },
    };

Color catColor(String id) => switch (items[id]?.cat) {
      'food' => id == 'water' ? Palette.category('water') : Palette.category('food'),
      'light' => Palette.category('light'),
      'med' => Palette.category('medical'),
      'comfort' => Palette.category('morale'),
      'defense' => Palette.category('defense'),
      _ => Palette.category('tool'),
    };

/// Envanterde gösterilecek sayı: şarjlı eşyalarda "6 gece" gibi.
String itemCount(GameState s, String id) {
  final n = s.n(id);
  final d = items[id];
  if (d != null && d.unit > 1) return '$n ${d.unitName!.v}';
  return '×$n';
}

String charImage(String id) => Images.character(id); // char_emir.jpg dahil

/// Kompakt aile şeridi: sağlık, akıl sağlığı, açlık/susuzluk.
class FamilyStrip extends StatelessWidget {
  final GameState s;
  const FamilyStrip(this.s, {super.key});
  @override
  Widget build(BuildContext context) {
    final list = s.chars.values.toList();
    return Row(children: [
      for (final c in list) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: CharChip(c))),
    ]);
  }
}

class CharChip extends StatelessWidget {
  final Char c;
  final bool large;
  const CharChip(this.c, {super.key, this.large = false});
  @override
  Widget build(BuildContext context) {
    final dim = !c.alive || c.away;
    final hc = switch (c.level) { 0 => Palette.oliveLight, 1 => Palette.ochre, 2 => Palette.rust, 3 => Palette.crisis, _ => Palette.paperDim };
    return Opacity(
      opacity: dim ? 0.55 : 1,
      child: BdCard(
        padding: const EdgeInsets.all(6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: large ? 1.2 : 1,
              child: ColorFiltered(
                colorFilter: c.alive ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.matrix([0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0, 0, 0, 1, 0]),
                child: BdImage(charImage(c.id), placeholder: nameOf(c.id).v, alignment: const Alignment(0, -0.6)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(nameOf(c.id).v, style: TextStyles.label.copyWith(color: Palette.paper, letterSpacing: 0.4), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(c.away ? lang.pick('Dışarıda', 'Away') : healthName(c).v, style: TextStyles.label.copyWith(color: c.away ? Palette.paperDim : hc, fontSize: 11, letterSpacing: 0)),
          if (c.alive) ...[
            const SizedBox(height: 5),
            Row(children: [
              Expanded(
                child: Text(lang.pick('Akıl sağlığı', 'Sanity'), style: TextStyles.label.copyWith(fontSize: 9.5, letterSpacing: 0, color: Palette.paperDim), maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
              ),
              Text('${c.sanity}', style: TextStyles.label.copyWith(fontSize: 10, letterSpacing: 0, color: Palette.band(c.band))),
            ]),
            const SizedBox(height: 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(value: c.sanity / 100, minHeight: 5, color: Palette.band(c.band), backgroundColor: Palette.concreteDark),
            ),
            const SizedBox(height: 4),
            Row(children: [
              Icon(Icons.restaurant, size: 12, color: c.hunger >= 3 ? Palette.crisis : c.hunger >= 2 ? Palette.ochre : Palette.paperDim),
              Text(' ${c.hunger}', style: TextStyles.label.copyWith(fontSize: 11, letterSpacing: 0)),
              const Spacer(),
              Icon(Icons.water_drop, size: 12, color: c.thirst >= 2 ? Palette.crisis : c.thirst >= 1 ? Palette.ochre : Palette.paperDim),
              Text(' ${c.thirst}', style: TextStyles.label.copyWith(fontSize: 11, letterSpacing: 0)),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// Defter kâğıdı görünümlü metin kartı (sabah notu, sonuç, gece raporu).
class PaperCard extends StatelessWidget {
  final List<T> lines;
  final String? heading;
  const PaperCard(this.lines, {super.key, this.heading});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(color: Gloom.paper(Gloom.of(context)), borderRadius: BorderRadius.circular(Radii.card), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (heading != null) ...[
          Text(heading!, style: TextStyles.label.copyWith(color: Palette.rust)),
          const SizedBox(height: 8),
        ],
        for (final (i, t) in lines.indexed)
          if (t.tr == '—')
            const Divider(color: Color(0x33000000), height: 18)
          else
            Reveal(
              delayMs: 80 * i.clamp(0, 10),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(t.v,
                    style: (t.tr.startsWith('+') || t.tr.startsWith('−'))
                        ? TextStyles.typewriter.copyWith(fontSize: 15, color: t.tr.startsWith('+') ? Palette.olive : Palette.rust, fontWeight: FontWeight.w700)
                        : TextStyles.typewriter.copyWith(fontSize: 16)),
              ),
            ),
      ]),
    );
  }
}

void showLines(BuildContext context, List<T> lines) {
  final text = lines.map((t) => t.v).where((x) => x.isNotEmpty).toList();
  if (text.isEmpty) return;
  final w = MediaQuery.sizeOf(context).width;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.fromLTRB(w > 560 ? (w - 520) / 2 : 16, 0, w > 560 ? (w - 520) / 2 : 16, 20),
      duration: Duration(milliseconds: 2500 + 900 * text.length),
      content: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Palette.paper,
          borderRadius: BorderRadius.circular(Radii.card),
          boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.edit_note, color: Palette.rust),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final x in text)
                Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(x, style: TextStyles.typewriter.copyWith(fontSize: 15, height: 1.4))),
            ]),
          ),
        ]),
      ),
    ));
}

/// Oyunun ortak onay penceresi: kâğıt başlık, koyu beton zemin, iki tam genişlik düğme.
Future<bool> confirmDialog(BuildContext context, {required String title, required String body, required String yes, required String no, IconData icon = Icons.help_outline}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => BdDialog(
      icon: icon,
      title: title,
      body: Text(body, style: TextStyles.body.copyWith(color: Palette.paperDim)),
      actions: [
        PrimaryButton(yes, onPressed: () => Navigator.pop(ctx, true)),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: SecondaryButton(no, onPressed: () => Navigator.pop(ctx, false))),
      ],
    ),
  );
  return r ?? false;
}

/// Oyun içi pencere kabuğu (onay, seçim, bilgi pencereleri bunu kullanır).
class BdDialog extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Widget body;
  final List<Widget> actions;
  const BdDialog({super.key, this.icon, required this.title, required this.body, required this.actions});
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Palette.concrete,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: Palette.ochre.withValues(alpha: 0.35))),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (icon != null) ...[
              Align(alignment: Alignment.centerLeft, child: Icon(icon, color: Palette.ochre, size: 28)),
              const SizedBox(height: 10),
            ],
            Text(title, style: TextStyles.title.copyWith(fontSize: 22)),
            const SizedBox(height: 10),
            body,
            const SizedBox(height: 20),
            ...actions,
          ]),
        ),
      ),
    );
  }
}
