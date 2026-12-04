import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/result_card.dart';

const _moraleItems = ['chess_set', 'playing_cards', 'magazine', 'storybook', 'survival_guide', 'guitar', 'photo_album'];
const _needsUsers = {'chess_set': 2, 'magazine': 1, 'storybook': 1, 'survival_guide': 1};

/// Sığınak: aile kartları, paylaştırma, envanter, tedavi, keşif, tezgâh, gün sonu.
/// İşlevler eski ekranla aynı; diyaloglar alttan açılan sayfalara dönüştü.
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final _food = <String>{}, _water = <String>{};

  String _itemName(String id) {
    final i = api.items[id];
    return i == null ? id : lang.pick(i.nameTr, i.nameEn);
  }

  String _charName(String id) => charNames[id]?[lang.value] ?? id;

  String _locationName(String id) {
    for (final l in api.lootTables) {
      if (l['location'] == id) return lang.pick(l['name_tr'] as String, l['name_en'] as String);
    }
    return id;
  }

  Future<void> _run(Future<GameResult?> f, {int? day}) async {
    final r = await f;
    if (!mounted) return;
    if (r == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(api.error ?? 'error')));
    } else if (r.messages.isNotEmpty) {
      await showResultCard(context, r, day: day);
    } else if (day != null && r.state.day != day) {
      // Gece mesajsız geçtiyse de geri bildirim ver.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lang.tn('quiet_night', r.state.day))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: api,
      builder: (context, _) {
        final s = api.state;
        if (s == null) return const Center(child: CircularProgressIndicator());
        final present = s.present.map((c) => c.id).toList();
        // Sabit sıra: sunucu yanıtında anahtar sırası değişebiliyor, kartlar yer değiştirmesin.
        const order = ['kemal', 'selin', 'defne', 'can'];
        int rank(String id) => order.contains(id) ? order.indexOf(id) : order.length;
        final chars = s.characters.values.toList()..sort((a, b) => rank(a.id).compareTo(rank(b.id)));
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(day: s.day),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (s.ended != null) ...[
                  BdCard(
                    color: Palette.rust.withValues(alpha: 0.25),
                    borderColor: Palette.rust,
                    child: Row(children: [
                      const Icon(Icons.flag, color: Palette.rust),
                      const SizedBox(width: 10),
                      Expanded(child: Text(lang.t('ended_${s.ended}'), style: TextStyles.heading)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                ],

                // Aile
                SectionLabel(lang.t('family_title')),
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth >= 600 ? 4 : 2;
                  final w = (c.maxWidth - 12 * (cols - 1)) / cols;
                  return Wrap(spacing: 12, runSpacing: 12, children: [
                    for (final ch in chars)
                      SizedBox(
                        width: w,
                        child: _CharacterCard(
                          c: ch,
                          name: _charName(ch.id),
                          food: _food.contains(ch.id),
                          water: _water.contains(ch.id),
                          onFood: () => setState(() => _food.contains(ch.id) ? _food.remove(ch.id) : _food.add(ch.id)),
                          onWater: () => setState(() => _water.contains(ch.id) ? _water.remove(ch.id) : _water.add(ch.id)),
                          onTreat: ch.level >= 1 && ch.present && ch.alive && !api.busy ? () => _treatSheet(ch, s) : null,
                        ),
                      ),
                  ]);
                }),
                const SizedBox(height: 12),
                PrimaryButton(
                  '${lang.t('ration')} · ${lang.t('food')} ${_food.length}/${s.count('canned_food')} · ${lang.t('water')} ${_water.length}/${s.count('water')}',
                  icon: Icons.restaurant,
                  color: Palette.olive,
                  busy: api.busy,
                  onPressed: _food.isEmpty && _water.isEmpty
                      ? null
                      : () async {
                          await _run(api.ration(_food.toList(), _water.toList()));
                          if (mounted) setState(() { _food.clear(); _water.clear(); });
                        },
                ),

                // Dışarıdakiler
                if (s.expeditions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionLabel(lang.t('out_now')),
                  for (final x in s.expeditions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BdCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(children: [
                          const Icon(Icons.hiking, color: Palette.ochre),
                          const SizedBox(width: 10),
                          Expanded(child: Text('${_charName('${x['char']}')} → ${_locationName('${x['location']}')}', style: TextStyles.body)),
                        ]),
                      ),
                    ),
                ],

                // Envanter
                const SizedBox(height: 24),
                SectionLabel(lang.t('inventory')),
                Text(lang.t('morale_hint'), style: TextStyles.bodyDim.copyWith(fontSize: 12)),
                const SizedBox(height: 10),
                _InventoryGrid(
                  // Eşya sırası seed'deki sort_order'a göre. api.items azalan sırayla geliyor
                  // (supabase order() varsayılanı ascending:false), o yüzden ters çevrilir.
                  entries: () {
                    final order = api.items.keys.toList().reversed.toList();
                    int rank(String id) => order.contains(id) ? order.indexOf(id) : order.length;
                    return s.inventory.entries.where((e) => e.value > 0).toList()..sort((a, b) => rank(a.key).compareTo(rank(b.key)));
                  }(),
                  nameOf: _itemName,
                  onUse: api.busy ? null : (id) => _useSheet(id, present),
                ),

                // Eylemler
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: SecondaryButton(lang.t('expedition_short'), icon: Icons.hiking, onPressed: api.busy || s.ended != null ? null : () => _expeditionSheet(present))),
                  const SizedBox(width: 10),
                  Expanded(child: SecondaryButton(lang.t('craft_short'), icon: Icons.handyman, onPressed: api.busy || s.ended != null ? null : _craftSheet)),
                ]),
                const SizedBox(height: 28),
                if (s.ended == null)
                  SizedBox(
                    height: 60,
                    child: PrimaryButton(lang.t('end_day'), icon: Icons.nightlight_round, color: Palette.rust, busy: api.busy, onPressed: () => _endDaySheet(s.day)),
                  )
                else
                  SecondaryButton(lang.t('new_game'), icon: Icons.restart_alt, onPressed: api.busy ? null : api.newGame),
              ]),
            ),
          ],
        );
      },
    );
  }

  // ---- Alttan açılan sayfalar ----

  Future<T?> _sheet<T>(Widget Function(BuildContext, StateSetter) build) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: StatefulBuilder(builder: build),
        ),
      ),
    );
  }

  Widget _sheetTitle(String t) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(t, style: TextStyles.title));

  Future<void> _useSheet(String item, List<String> present) async {
    final need = _needsUsers[item] ?? 0;
    if (need == 0) return _run(api.useItem(item, const []));
    final picked = <String>{};
    final ok = await _sheet<bool>((ctx, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _sheetTitle(_itemName(item)),
          Text('${lang.t('who_uses')} ${lang.tn('need_n', need)}', style: TextStyles.bodyDim),
          const SizedBox(height: 8),
          for (final id in present)
            CheckboxListTile(
              value: picked.contains(id),
              title: Text(_charName(id), style: TextStyles.body),
              secondary: _Avatar(id: id, size: 36),
              activeColor: Palette.ochre,
              onChanged: (v) => set(() => v! ? picked.add(id) : picked.remove(id)),
            ),
          const SizedBox(height: 12),
          PrimaryButton(lang.t('use'), onPressed: picked.length >= need ? () => Navigator.pop(ctx, true) : null),
        ]));
    if (ok == true) await _run(api.useItem(item, picked.toList()));
  }

  Future<void> _treatSheet(Character c, GameState s) async {
    final opts = <String?, String>{
      if (s.count('first_aid_kit') > 0) 'first_aid_kit': _itemName('first_aid_kit'),
      if (s.count('fever_pills') > 0 && c.ailment == 'sick') 'fever_pills': _itemName('fever_pills'),
      if (c.id != 'selin') null: lang.pick('Selin baksın (%30)', 'Selin looks after (30%)'),
    };
    final choice = await _sheet<String>((ctx, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _sheetTitle('${lang.t('treat')}: ${_charName(c.id)}'),
          for (final e in opts.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BdCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                onTap: () => Navigator.pop(ctx, e.key ?? '-'),
                child: Row(children: [
                  Icon(e.key == null ? Icons.volunteer_activism : Icons.medical_services, color: Palette.ochre),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.value, style: TextStyles.body)),
                ]),
              ),
            ),
        ]));
    if (choice != null) await _run(api.treat(c.id, choice == '-' ? null : choice));
  }

  Future<void> _expeditionSheet(List<String> present) async {
    String? who, where;
    final ok = await _sheet<bool>((ctx, set) => SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _sheetTitle(lang.t('expedition')),
            Text(lang.t('who'), style: TextStyles.label),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final id in present)
                ChoiceChip(
                  label: Text(_charName(id)),
                  avatar: _Avatar(id: id, size: 24),
                  selected: who == id,
                  selectedColor: Palette.ochre.withValues(alpha: 0.3),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => set(() => who = id),
                ),
            ]),
            const SizedBox(height: 16),
            Text(lang.t('where'), style: TextStyles.label),
            const SizedBox(height: 8),
            for (final l in api.lootTables)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BdCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  borderColor: where == l['location'] ? Palette.ochre : null,
                  onTap: () => set(() => where = l['location'] as String),
                  child: Row(children: [
                    Icon(where == l['location'] ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: Palette.ochre),
                    const SizedBox(width: 12),
                    Expanded(child: Text(lang.pick(l['name_tr'] as String, l['name_en'] as String), style: TextStyles.body)),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            PrimaryButton(lang.t('expedition'), icon: Icons.hiking, onPressed: who != null && where != null ? () => Navigator.pop(ctx, true) : null),
          ]),
        ));
    if (ok == true) await _run(api.expedition(who!, where!));
  }

  Future<void> _craftSheet() async {
    final id = await _sheet<String>((ctx, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _sheetTitle(lang.t('craft')),
          for (final r in api.recipes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BdCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                onTap: () => Navigator.pop(ctx, r['id'] as String),
                child: Row(children: [
                  const Icon(Icons.handyman, color: Palette.ochre),
                  const SizedBox(width: 12),
                  Expanded(child: Text(lang.pick(r['name_tr'] as String, r['name_en'] as String), style: TextStyles.body)),
                ]),
              ),
            ),
        ]));
    if (id != null) await _run(api.craft(id));
  }

  Future<void> _endDaySheet(int day) async {
    final ok = await _sheet<bool>((ctx, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _sheetTitle(lang.t('end_day_q')),
          Text(lang.t('end_day_d'), style: TextStyles.body),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: SecondaryButton(lang.t('cancel'), onPressed: () => Navigator.pop(ctx, false))),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(lang.t('end_day'), color: Palette.rust, onPressed: () => Navigator.pop(ctx, true))),
          ]),
        ]));
    if (ok == true) await _run(api.endDay(), day: day);
  }
}

// ---- Parçalar ----

class _Header extends StatelessWidget {
  final int day;
  const _Header({required this.day});
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 170 + top,
      child: Stack(fit: StackFit.expand, children: [
        const BdImage(Images.bunker, alignment: Alignment(0, -0.2), color: Palette.concreteLight),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99000000), Color(0x662B2A27), Color(0xFF353330)],
              stops: [0, 0.5, 1],
            ),
          ),
        ),
        Positioned(top: top + 4, right: 12, child: const LangToggle()),
        Positioned(
          left: 16,
          right: 16,
          bottom: 14,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Text(lang.t('tab_shelter'), style: TextStyles.display)),
            BdBadge('${lang.t('day')} $day / ${SeriesInfo.totalDays}', color: Palette.ochre, filled: true),
          ]),
        ),
      ]),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String id;
  final double size;
  const _Avatar({required this.id, this.size = 48});
  @override
  Widget build(BuildContext context) => ClipOval(
        child: SizedBox(width: size, height: size, child: BdImage(Images.character(id), placeholder: charNames[id]?[lang.value] ?? id)),
      );
}

class _CharacterCard extends StatelessWidget {
  final Character c;
  final String name;
  final bool food, water;
  final VoidCallback onFood, onWater;
  final VoidCallback? onTreat;
  const _CharacterCard({required this.c, required this.name, required this.food, required this.water, required this.onFood, required this.onWater, this.onTreat});

  @override
  Widget build(BuildContext context) {
    if (!c.alive) {
      return Opacity(
        opacity: 0.45,
        child: BdCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ColorFiltered(colorFilter: const ColorFilter.matrix(_grey), child: _Avatar(id: c.id, size: 44)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyles.heading.copyWith(fontSize: 16)),
              Text(lang.t('dead'), style: TextStyles.bodyDim),
            ])),
          ]),
        ),
      );
    }
    final healthColor = switch (c.level) { 0 => Palette.oliveLight, 1 => Palette.ochre, 2 => Palette.rust, _ => Palette.crisis };
    return BdCard(
      padding: const EdgeInsets.all(12),
      borderColor: c.band == 'crisis' ? Palette.crisis.withValues(alpha: 0.7) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _Avatar(id: c.id, size: 48),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyles.heading.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              c.present
                  ? BdBadge(lang.t(c.healthKey), color: healthColor)
                  : BdBadge(lang.t('away'), color: Palette.paperDim, icon: Icons.hiking),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        SanityBar(value: c.sanity, band: c.band),
        const SizedBox(height: 10),
        Row(children: [
          _Need(icon: Icons.restaurant, label: lang.t('hunger'), days: c.hunger, warnAt: 4),
          const SizedBox(width: 8),
          _Need(icon: Icons.water_drop, label: lang.t('thirst'), days: c.thirst, warnAt: 3),
        ]),
        if (c.present) ...[
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _Toggle(icon: Icons.restaurant, label: lang.t('give_food'), short: lang.t('food'), on: food, onTap: onFood)),
            const SizedBox(width: 6),
            Expanded(child: _Toggle(icon: Icons.water_drop, label: lang.t('give_water'), short: lang.t('water'), on: water, onTap: onWater)),
          ]),
        ],
        if (onTreat != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: kMinTap,
            child: TextButton.icon(
              onPressed: onTreat,
              style: TextButton.styleFrom(foregroundColor: Palette.ochre),
              icon: const Icon(Icons.medical_services, size: 18),
              label: Text(lang.t('treat'), style: TextStyles.button.copyWith(fontSize: 14)),
            ),
          ),
        ],
      ]),
    );
  }

  static const _grey = <double>[
    0.33, 0.33, 0.33, 0, 0,
    0.33, 0.33, 0.33, 0, 0,
    0.33, 0.33, 0.33, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

/// Açlık/susuzluk göstergesi: son yemekten/sudan beri geçen gün.
/// Kırmızı eşik = sağlık cezasının başladığı gün (Bölüm 11c: açlık 4, susuzluk 3). Yalnızca gösterim.
class _Need extends StatelessWidget {
  final IconData icon;
  final String label;
  final int days, warnAt;
  const _Need({required this.icon, required this.label, required this.days, required this.warnAt});
  @override
  Widget build(BuildContext context) {
    final color = days >= warnAt ? Palette.crisis : (days >= warnAt - 1 ? Palette.ochre : Palette.paperDim);
    return Expanded(
      child: Tooltip(
        message: '$label: ${lang.tn('days_short', days)}',
        child: Row(children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(child: Text(lang.tn('days_short', days), style: TextStyles.label.copyWith(color: color, letterSpacing: 0.3), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Yemek/su ver düğmesi (seçilebilir, 48 px).
class _Toggle extends StatelessWidget {
  final IconData icon;
  final String label, short;
  final bool on;
  final VoidCallback onTap;
  const _Toggle({required this.icon, required this.label, required this.short, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      button: true,
      label: label,
      child: Material(
        color: on ? Palette.ochre : Palette.concrete,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: kMinTap,
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(on ? Icons.check : icon, size: 17, color: on ? Palette.ink : Palette.paperDim),
                const SizedBox(width: 4),
                Flexible(child: Text(short, overflow: TextOverflow.ellipsis, style: TextStyles.label.copyWith(color: on ? Palette.ink : Palette.paperDim, letterSpacing: 0.2))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _InventoryGrid extends StatelessWidget {
  final List<MapEntry<String, int>> entries;
  final String Function(String) nameOf;
  final void Function(String)? onUse;
  const _InventoryGrid({required this.entries, required this.nameOf, this.onUse});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return Text(lang.t('empty_inventory'), style: TextStyles.bodyDim);
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / 86).floor().clamp(3, 8);
      final w = (c.maxWidth - 8 * (cols - 1)) / cols;
      return Wrap(spacing: 8, runSpacing: 8, children: [
        for (final e in entries) SizedBox(width: w, child: _ItemTile(id: e.key, count: e.value, name: nameOf(e.key), onUse: onUse)),
      ]);
    });
  }
}

class _ItemTile extends StatelessWidget {
  final String id, name;
  final int count;
  final void Function(String)? onUse;
  const _ItemTile({required this.id, required this.name, required this.count, this.onUse});

  @override
  Widget build(BuildContext context) {
    final item = api.items[id];
    final morale = _moraleItems.contains(id);
    final color = Palette.category(item?.category ?? '');
    return Semantics(
      button: morale,
      label: '$name ×$count',
      child: Material(
        color: Palette.concreteLight,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: morale && onUse != null ? () => onUse!(id) : null,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: id == 'carrot_plush'
                        ? BdImage(Images.character('havuc'), placeholder: name, color: color)
                        : item?.iconPath != null
                            ? BdImage(item!.iconPath!, placeholder: name, color: color, fit: BoxFit.contain)
                            : BdPlaceholder(label: name, color: color),
                  ),
                  Positioned(
                    right: 3,
                    bottom: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(6)),
                      child: Text('×$count', style: TextStyles.label.copyWith(color: Palette.paper, fontSize: 11, letterSpacing: 0)),
                    ),
                  ),
                  if (morale)
                    const Positioned(left: 4, top: 4, child: Icon(Icons.favorite, size: 14, color: Palette.ochre)),
                ]),
              ),
              const SizedBox(height: 5),
              Text(name, style: TextStyles.bodyDim.copyWith(fontSize: 11, height: 1.15), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      ),
    );
  }
}
