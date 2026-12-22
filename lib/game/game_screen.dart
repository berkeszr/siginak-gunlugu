import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../screens/episode_screen.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'crowd.dart';
import 'engine.dart';
import 'offers.dart';
import 'onboarding.dart';
import 'paywall.dart';
import 'premium.dart';
import 'progress.dart';
import 'scavenge.dart';
import 'share_card.dart';
import 'store.dart';
import 'story.dart';
import 'texts.dart';
import '../music.dart';
import '../share_image.dart';
import '../web_nav.dart';
import 'ui_common.dart';
import 'videos.dart';

/// Oyunun tam ekran akışı: Gün 0 → (sabah → olay → sonuç → akşam → gece) × 20 → son.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  static void open(BuildContext context) => Navigator.of(context).push(PageRouteBuilder(
        transitionDuration: Motion.of(context, Motion.slow),
        pageBuilder: (_, __, ___) => const GameScreen(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Motion.curve), child: child),
      ));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: lang,
      builder: (context, _, __) => ListenableBuilder(
        listenable: gameStore,
        builder: (context, _) {
          final g = gameStore.game;
          if (g == null) return const Scaffold(body: SizedBox());
          final s = g.s;
          final body = switch (s.phase) {
            'intro' => _Intro(g),
            'scavenge' => _Scavenge(g),
            'pack' => _Pack(g),
            'morning' => _Morning(g, key: ValueKey('m${s.day}')),
            'event' => _Event(g),
            'result' => _Lines(
                heading: event(g).title.v,
                choice: _chosenLabel(g),
                lines: s.result,
                image: eventImage(s.eventId!),
                video: resultVideo(g),
                crowd: _crowdCard(g),
                button: lang.pick('Devam', 'Continue'),
                onNext: () => gameStore.act((g) => g.finishResult()),
              ),
            'evening' => _Evening(g),
            'night' => _Lines(
                heading: lang.pick('Gece ${s.day}', 'Night ${s.day}'),
                lines: s.night.isEmpty ? [const T('Sakin bir gece.', 'A quiet night.')] : s.night,
                image: s.expeditions.isNotEmpty ? gameImage('expedition') : Images.bunker,
                button: s.ending != null ? lang.pick('Sonu gör', 'See the ending') : lang.pick('Gün ${s.day + 1}', 'Day ${s.day + 1}'),
                onNext: () async {
                  // Demo sonu (Premium.paywallDay) yumuşak paywall: kilit açılmazsa kayıt korunur, oyuncu ana ekrana döner.
                  if (s.ending == null && premium.needsPaywall(s.day)) {
                    if (!await PaywallScreen.open(context, g)) return;
                  }
                  gameStore.act((g) => g.nextDay());
                },
              ),
            _ => _End(g),
          };
          final gloom = Gloom.forDay(s.day, ending: s.ending);
          return Scaffold(
            body: Gloom(
              value: gloom,
              child: GrainBackground(
              gloom: gloom,
              child: SafeArea(
                bottom: false,
                child: Column(children: [
                  _TopBar(g),
                  Expanded(
                    child: LayoutBuilder(builder: (context, box) {
                    final wide = box.maxWidth >= 900 && (s.day > 0 || s.phase == 'scavenge');
                    final main = Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: AnimatedSwitcher(
                      duration: Motion.of(context, Motion.medium),
                      switchInCurve: Motion.curve,
                      child: KeyedSubtree(key: ValueKey('${s.phase}-${s.day}'), child: body),
                    )));
                    if (!wide) return main;
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: main),
                          const SizedBox(width: 16),
                          Container(
                            width: 300,
                            margin: const EdgeInsets.fromLTRB(0, 4, 16, 16),
                            decoration: BoxDecoration(
                              color: Palette.concreteDark.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(Radii.card),
                              border: Border.all(color: Palette.paper.withValues(alpha: 0.06)),
                            ),
                            child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: InventoryPanel(g)),
                          ),
                        ]),
                      ),
                    );
                  }),
                  ),
                ]),
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}

Ev event(Game g) => g.event;

/// Olay görselleri (assets/game/, Higgsfield seedream_5_0_flash, 04_Oyun_Olaylari).
/// Benzer olaylar ortak görsel kullanır; eşlemesi olmayan olay sığınak görseline düşer.
const _imageOf = <String, String>{
  // 20 günlük hikâye. dayXX = o günün bölümünden kare, diğerleri hazır oyun görseli.
  'S01': 'e01', 'S02': 'defne_ladder', 'S03': 'emir', 'S04': 'e05', 'S05': 'stranger_girl',
  'S06': 'radio', 'S07': 'drone', 'S08': 'e14', 'S09': 'cake', 'S10': 'day10',
  'S11': 'grandpa', 'S12': 'day12', 'S13': 'day13', 'S14': 'day14', 'S15': 'day15',
  'S16': 'day16', 'S17': 'day17', 'S18': 'sky', 'S19': 'last_night', 'S20': 'convoy',
  'H01': 'stranger_girl', 'H02': 'grandpa', 'H03': 'radio', 'H04': 'wall_art',
  'E01': 'e01', 'E05': 'e05', 'E13': 'e13', 'E72': 'e13',
  'E14': 'e14', 'E39': 'e14', 'E78': 'e14', 'E95': 'e14', 'E96': 'e14', 'E113': 'e14',
  'E02': 'knock', 'E25': 'knock', 'E32': 'knock', 'E84': 'knock', 'E114': 'knock',
  'E22': 'parcel', 'E117': 'parcel',
  'E03': 'rats',
  'E04': 'vent', 'E50': 'vent', 'E56': 'vent', 'E91': 'vent', 'E94': 'vent', 'E112': 'vent',
  'E06': 'radio', 'E55': 'radio', 'E63': 'radio', 'E64': 'radio', 'E82': 'radio', 'E83': 'radio', 'E109': 'radio',
  'E07': 'defne_ladder', 'E40': 'defne_ladder', 'E41': 'defne_ladder', 'E86': 'defne_ladder',
  'E08': 'chess', 'E30': 'chess', 'E90': 'chess', 'E103': 'chess',
  'E09': 'emir', 'E35': 'emir', 'E36': 'emir',
  'E67': 'kids_club', 'E68': 'kids_club', 'E69': 'kids_club', 'E111': 'kids_club',
  'E10': 'leak', 'E53': 'leak', 'E81': 'leak',
  'E11': 'night_dig', 'E70': 'night_dig', 'E97': 'night_dig',
  'E12': 'quarantine', 'E85': 'quarantine',
  'E15': 'cat', 'E65': 'cat', 'E66': 'cat',
  'E16': 'drone',
  'E17': 'cold',
  'E18': 'search', 'E45': 'search', 'E61': 'search', 'E105': 'search',
  'E19': 'argue', 'E49': 'argue', 'E58': 'argue',
  'E20': 'cake', 'E46': 'cake', 'E80': 'cake', 'E89': 'cake', 'E104': 'cake',
  'E21': 'walkie', 'E98': 'walkie',
  'E23': 'grandpa', 'E37': 'grandpa', 'E38': 'grandpa', 'E101': 'grandpa',
  'E24': 'selin', 'E43': 'selin', 'E47': 'selin', 'E73': 'selin', 'E93': 'selin', 'E116': 'selin',
  'E26': 'bucket', 'E102': 'bucket',
  'E27': 'nightmare', 'E48': 'nightmare',
  'E28': 'guitar', 'E71': 'guitar',
  'E29': 'kemal', 'E42': 'kemal', 'E75': 'kemal', 'E79': 'kemal', 'E100': 'kemal', 'E107': 'kemal',
  'E31': 'convoy', 'E34': 'convoy', 'E60': 'convoy', 'E87': 'convoy',
  'E54': 'dog',
  'E33': 'stranger_girl',
  'E44': 'phone', 'E52': 'phone', 'E110': 'phone', 'E118': 'phone',
  'E51': 'neighbour', 'E76': 'neighbour', 'E77': 'neighbour',
  'E74': 'wall_art', 'E92': 'wall_art',
  'E57': 'sky', 'E59': 'sky', 'E62': 'sky', 'E88': 'sky', 'E106': 'sky', 'E108': 'sky',
  'E115': 'last_night', 'E119': 'last_night',
  'E99': 'map',
};

String gameImage(String key) => 'assets/game/$key.jpg';
String eventImage(String id) => _imageOf[id] == null ? Images.bunker : gameImage(_imageOf[id]!);

class _TopBar extends StatelessWidget {
  final Game g;
  const _TopBar(this.g);
  @override
  Widget build(BuildContext context) {
    final s = g.s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      child: Row(children: [
        IconButton(icon: const Icon(Icons.close), tooltip: lang.pick('Kapat', 'Close'), onPressed: () => Navigator.of(context).maybePop()),
        if (s.day > 0) ...[
          Text(lang.up(lang.pick('Gün ${s.day}', 'Day ${s.day}')), style: TextStyles.title.copyWith(fontSize: 20)),
          Text(' / ${Game.lastDay}', style: TextStyles.bodyDim),
        ],
        const Spacer(),
        if (s.phase == 'scavenge') ...[
          _CarryCounter(g.carriedCount, g.carryCap),
          const SizedBox(width: 8),
        ],
        if (s.day > 0 && MediaQuery.sizeOf(context).width < 900)
          IconButton(
            icon: const Icon(Icons.backpack_outlined),
            tooltip: lang.pick('Envanter', 'Inventory'),
            onPressed: () => showModalBottomSheet(context: context, backgroundColor: Palette.concrete, isScrollControlled: true, builder: (_) => _InventorySheet(g)),
          ),
        const MusicToggle(),
        const LangToggle(),
      ]),
    );
  }
}

/// Sağ üstte, eşya toplarken: 🎒 3 / 12. Her alışta kısa bir büyüme animasyonu.
class _CarryCounter extends StatelessWidget {
  final int n, limit;
  const _CarryCounter(this.n, this.limit);
  @override
  Widget build(BuildContext context) {
    final full = n >= limit;
    return Semantics(
      label: lang.pick('Taşınan eşya $n / $limit', 'Carried $n / $limit'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: full ? Palette.ochre : Palette.concreteDark,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Palette.ochre.withValues(alpha: 0.7)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.backpack_outlined, size: 18, color: full ? Palette.concreteDark : Palette.ochre),
          const SizedBox(width: 6),
          TweenAnimationBuilder<double>(
            key: ValueKey(n),
            tween: Tween(begin: 1.35, end: 1),
            duration: Motion.of(context, Motion.medium),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Text('$n', style: TextStyles.heading.copyWith(fontSize: 17, color: full ? Palette.concreteDark : Palette.paper)),
          ),
          Text(' / $limit', style: TextStyles.bodyDim.copyWith(color: full ? Palette.concreteDark : Palette.paperDim)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ Gün 0
class _Intro extends StatelessWidget {
  final Game g;
  const _Intro(this.g);
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: AspectRatio(aspectRatio: 2.2, child: BdImage(Images.cover, placeholder: SeriesInfo.title.v, alignment: const Alignment(0, -0.6)))),
      const SizedBox(height: 16),
      Text(lang.up(lang.pick('Gün 0: Son dakikalar', 'Day 0: The last minutes')), style: TextStyles.title),
      const SizedBox(height: 12),
      const PaperCard([
        T('Her şey sıradan bir salı akşamı başladı. Sonra bütün telefonlar aynı anda öttü: "Dışarı çıkmayın. Kapınızı kimseye açmayın."', 'It all started on an ordinary Tuesday. Then every phone went off at once: "Stay inside. Open your door to no one."'),
        T('Gri Ateş. Havadan bulaşıyor. Ve çok hızlı. Dış hava en az yirmi gün tehlikeli.', 'Grey Fever. Airborne. And fast. The outside air will be deadly for at least twenty days.'),
        T('Aydın ailesi dedenin herkesin dalga geçtiği bahçe sığınağına koştu. Artık kimse gülmüyordu.', 'The Aydın family ran for Grandpa\'s garden bunker, the one everyone mocked. Nobody was laughing now.'),
        T('Can, Havuç\'u kaptı. Defne günlüğünü. Aşağıda dededen kalma bir kova, iki mum, bir battaniye ve bir hayatta kalma kitabı vardı. Gerisi yoktu.', 'Jan grabbed Carrot. Defne, her diary. Down below: Grandpa\'s old bucket, two candles, a blanket and a survival guide. Nothing else.'),
        T('Selin çocukları sığınağa indirdi. Kemal kapağın başında durdu: birkaç dakikası vardı. Ne taşırsa, yirmi gün o kadar.', 'Selin took the kids down into the bunker. Kemal stood at the hatch: he had a few minutes. Whatever he carried was all they\'d have for twenty days.'),
      ]),
      if (introVideo(g) != null) ...[
        const SizedBox(height: 14),
        WatchVideoButton(introVideo(g)!, lang.pick('Gün 0: Son dakikalar', 'Day 0: The last minutes')),
      ],
      const SizedBox(height: 18),
      Text(lang.pick('Evde 5 oda var. Hepsinden toplam ${g.carryCap} eşya taşıyabilirsin. Neyi seçersen, sığınakta sadece o olacak.', 'The house has 5 rooms. You can carry ${g.carryCap} things in total from all of them. Whatever you choose is all you\'ll have in the bunker.'), style: TextStyles.bodyDim),
      const SizedBox(height: 12),
      PrimaryButton(lang.pick('Eve koş', 'Run into the house'), icon: Icons.directions_run,
          onPressed: () => g.carryCap == 10 && canOpenHouseRaid ? openHouseRaid(lang.value) : gameStore.act((g) => g.startScavenge())),
    ]);
  }
}

// ------------------------------------------------------------------ Gün 0: son dakikalar
class _Scavenge extends StatefulWidget {
  final Game g;
  const _Scavenge(this.g);
  @override
  State<_Scavenge> createState() => _ScavengeState();
}

class _ScavengeState extends State<_Scavenge> {
  String? room;

  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final n = g.carriedCount;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: AspectRatio(aspectRatio: 2.4, child: BdImage(gameImage('scavenge'), alignment: const Alignment(0, -0.3)))),
      const SizedBox(height: 12),
      const TipBanner('scavenge', Tips.scavenge),
      Text(lang.up(lang.pick('Son dakikalar', 'The last minutes')), style: TextStyles.title),
      const SizedBox(height: 10),
      _CarryBar(n, g.carryCap),
      const SizedBox(height: 8),
      Text(carryLine(n, g.carryCap).v, style: TextStyles.body.copyWith(color: Palette.ochre, fontStyle: FontStyle.italic)),
      const SizedBox(height: 16),
      if (room == null) ...[
        for (final r in rooms) _roomCard(g, r),
        const SizedBox(height: 10),
        if (!wide && n > 0) ...[
          SectionLabel(lang.pick('Taşınanlar', 'Carried down')),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final id in g.s.inv.keys) BdBadge('${itemName(id).v} ${itemCount(g.s, id)}', icon: itemIcon(id), color: Palette.paper)]),
          const SizedBox(height: 14),
        ],
        PrimaryButton(
          n >= g.carryCap ? lang.pick('Sığınağa in', 'Go down to the bunker') : lang.pick('Sığınağa in ($n/${g.carryCap})', 'Go down ($n/${g.carryCap})'),
          icon: Icons.south,
          onPressed: () => _goDown(context, g),
        ),
      ] else
        _roomView(g, roomOf(room!)),
    ]);
  }

  Widget _roomCard(Game g, Room r) {
    final left = g.roomItems(r.id).length;
    final took = g.carried.where((e) => e['room'] == r.id).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BdCard(
        onTap: () => setState(() => room = r.id),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(_roomIcon(r.id), color: Palette.ochre),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.name.v, style: TextStyles.heading.copyWith(fontSize: 16)),
              Text(left == 0 ? lang.pick('Boşaldı', 'Emptied') : lang.pick('$left şey gözüne çarpıyor', '$left things catch your eye'), style: TextStyles.bodyDim.copyWith(fontSize: 12)),
            ]),
          ),
          if (took > 0) BdBadge(lang.pick('$took alındı', '$took taken'), icon: Icons.check, color: Palette.ochre),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Palette.paperDim),
        ]),
      ),
    );
  }

  Widget _roomView(Game g, Room r) {
    final list = g.roomItems(r.id);
    final taken = [for (final (i, e) in g.carried.indexed) if (e['room'] == r.id) (i, e)];
    final full = g.armsFull;
    Widget row(Map<String, dynamic> e, {required bool checked, VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Opacity(
            opacity: onTap == null ? 0.45 : 1,
            child: BdCard(
              borderColor: checked ? Palette.ochre : null,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: onTap,
              child: Row(children: [
                Icon(checked ? Icons.check_box : Icons.check_box_outline_blank, color: checked ? Palette.ochre : Palette.paperDim),
                const SizedBox(width: 10),
                Icon(itemIcon(e['id'] as String), size: 18, color: catColor(e['id'] as String)),
                const SizedBox(width: 8),
                Expanded(child: Text(itemName(e['id'] as String).v, style: TextStyles.body.copyWith(fontWeight: FontWeight.w600))),
                Text(_qty(e['id'] as String, e['qty'] as int), style: TextStyles.bodyDim),
              ]),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Icon(_roomIcon(r.id), color: Palette.ochre),
        const SizedBox(width: 8),
        Expanded(child: Text(r.name.v, style: TextStyles.title.copyWith(fontSize: 22))),
      ]),
      const SizedBox(height: 6),
      Text(r.flavor.v, style: TextStyles.bodyDim.copyWith(fontStyle: FontStyle.italic)),
      const SizedBox(height: 6),
      Text(
        full
            ? lang.pick('Kolların dolu. Bir şeyi bırakmak için işaretini kaldır.', 'Your arms are full. Untick something to put it back.')
            : lang.pick('Dokununca alırsın, tekrar dokununca geri bırakırsın.', 'Tap to take, tap again to put it back.'),
        style: TextStyles.bodyDim.copyWith(fontSize: 13),
      ),
      const SizedBox(height: 10),
      for (final (i, e) in taken) row(e, checked: true, onTap: () => gameStore.act((g) => g.putBack(i))),
      for (final (i, e) in list.indexed) row(e, checked: false, onTap: full ? null : () => gameStore.act((g) => g.takeItem(r.id, i))),
      if (list.isEmpty && taken.isEmpty) Text(lang.pick('Burada alınacak bir şey kalmadı.', 'Nothing left to take here.'), style: TextStyles.bodyDim),
      const SizedBox(height: 10),
      PrimaryButton(lang.pick('Odalara dön', 'Back to the rooms'), icon: Icons.arrow_back, onPressed: () => setState(() => room = null)),
    ]);
  }

  Future<void> _goDown(BuildContext context, Game g) async {
    final n = g.carriedCount;
    if (n < g.carryCap) {
      final ok = await confirmDialog(
        context,
        title: lang.pick('Sığınağa inilsin mi?', 'Go down now?'),
        body: n == 0
            ? lang.pick('Hiçbir şey almadın. Sığınakta yalnızca dededen kalanlar olacak.', 'You haven\'t taken anything. The bunker will only have Grandpa\'s things.')
            : lang.pick('Daha ${g.carryCap - n} eşya alabilirsin. Kapak kapanınca geri dönülmez.', 'You can still take ${g.carryCap - n} more. Once the hatch closes there\'s no going back.'),
        yes: lang.pick('İn', 'Go down'),
        no: lang.pick('Devam et', 'Keep looking'),
      );
      if (!ok) return;
    }
    gameStore.act((g) => g.finishScavenge());
  }

  String _qty(String id, int q) {
    final d = items[id];
    if (d != null && d.unit > 1) return '${(q / d.unit).ceil()} · $q ${d.unitName!.v}';
    return '×$q';
  }

  IconData _roomIcon(String id) => switch (id) {
        'kitchen' => Icons.kitchen,
        'bathroom' => Icons.bathtub_outlined,
        'living' => Icons.weekend_outlined,
        'defne' => Icons.bed_outlined,
        _ => Icons.garage_outlined,
      };
}

/// Taşınan eşya: 10 parçalı çubuk, dolan parçalar.
class _CarryBar extends StatelessWidget {
  final int n, limit;
  const _CarryBar(this.n, this.limit);
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: lang.pick('Taşınan eşya $n / $limit', 'Carried $n / $limit'),
      child: Row(children: [
        for (var i = 0; i < limit; i++)
          Expanded(
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.medium),
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: i < n ? Palette.ochre : Palette.concreteLight,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ]),
    );
  }
}

// ------------------------------------------------------------------ Gün 0 sonu: iki yığın
class _Pack extends StatelessWidget {
  final Game g;
  const _Pack(this.g);
  @override
  Widget build(BuildContext context) {
    Widget pile(String k, String title, List<(String, int)> items, Color c) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: BdCard(
            onTap: () => gameStore.act((g) => g.choosePack(k)),
            padding: const EdgeInsets.all(16),
            borderColor: c.withValues(alpha: 0.6),
            child: Row(children: [
              _KeyDot(k),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyles.heading.copyWith(fontSize: 17)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final (id, q) in items) BdBadge('${itemName(id).v} ×$q', icon: itemIcon(id), color: Palette.paper),
                  ]),
                ]),
              ),
              const Icon(Icons.arrow_forward, color: Palette.paperDim),
            ]),
          ),
        );
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: AspectRatio(aspectRatio: 2.4, child: BdImage(gameImage('scavenge'), alignment: const Alignment(0, -0.3)))),
      const SizedBox(height: 14),
      Text(lang.up(lang.pick('Kapağa son koşu', 'One last run')), style: TextStyles.title),
      const SizedBox(height: 8),
      PaperCard([const T('Masada iki yığın kalmıştı. Yalnızca birine vakit vardı.', 'Two piles were left on the table. Time for only one.')]),
      const SizedBox(height: 16),
      pile('A', lang.pick('Haber paketi', 'The news pile'), const [('radio', 1), ('canned', 4), ('playing_cards', 1)], Palette.ochre),
      pile('B', lang.pick('Bakım paketi', 'The care pile'), const [('first_aid_kit', 1), ('water', 4), ('magazine', 1)], Palette.rust),
    ]);
  }
}

// ------------------------------------------------------------------ sabah + paylaştırma
class _Morning extends StatefulWidget {
  final Game g;
  const _Morning(this.g, {super.key});
  @override
  State<_Morning> createState() => _MorningState();
}

class _MorningState extends State<_Morning> {
  late Set<String> food, water;

  @override
  void initState() {
    super.initState();
    final r = widget.g.suggestRation();
    food = {...r.food};
    water = {...r.water};
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final s = g.s;
    final foodLeft = g.foodAvailable() - food.length;
    final waterLeft = s.n('water') - water.length;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      const TipBanner('morning', Tips.morning),
      PaperCard(s.morning, heading: lang.up(lang.pick('Sabah', 'Morning'))),
      const SizedBox(height: 14),
      FamilyStrip(s),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: SectionLabel(lang.pick('Paylaştırma', 'Rations'))),
        BdBadge('${lang.pick('Yemek', 'Food')} $foodLeft', icon: Icons.restaurant, color: foodLeft <= 2 ? Palette.crisis : Palette.paper),
        const SizedBox(width: 6),
        BdBadge('${lang.pick('Su', 'Water')} $waterLeft', icon: Icons.water_drop, color: waterLeft <= 2 ? Palette.crisis : Palette.paper),
      ]),
      const SizedBox(height: 4),
      Text(lang.pick('Öneri hazır: gün aşırı yemek, üç günde bir su; önce hasta ve çocuklar. İstediğin gibi değiştir.', 'Suggested: food every other day, water every third day; the sick and kids first. Change it as you like.'), style: TextStyles.bodyDim.copyWith(fontSize: 13)),
      const SizedBox(height: 8),
      for (final c in s.present)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: BdCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nameOf(c.id).v, style: TextStyles.heading.copyWith(fontSize: 16)),
                  Text(_needText(c), style: TextStyles.bodyDim.copyWith(fontSize: 12)),
                ]),
              ),
              _Toggle(Icons.restaurant, food.contains(c.id), enabled: food.contains(c.id) || foodLeft > 0, onTap: () => setState(() => food.contains(c.id) ? food.remove(c.id) : food.add(c.id))),
              const SizedBox(width: 8),
              _Toggle(Icons.water_drop, water.contains(c.id), enabled: water.contains(c.id) || waterLeft > 0, onTap: () => setState(() => water.contains(c.id) ? water.remove(c.id) : water.add(c.id))),
            ]),
          ),
        ),
      const SizedBox(height: 10),
      PrimaryButton(lang.pick('Güne başla', 'Start the day'), icon: Icons.wb_sunny_outlined, onPressed: () => gameStore.act((g) => g.applyRation(food, water))),
    ]);
  }

  String _needText(Char c) {
    final parts = <String>[
      c.hunger == 0 ? lang.pick('dün yedi', 'ate yesterday') : lang.pick('${c.hunger + 1} gündür yemedi', 'no food for ${c.hunger + 1} days'),
      c.thirst == 0 ? lang.pick('dün içti', 'drank yesterday') : lang.pick('${c.thirst + 1} gündür susuz', 'no water for ${c.thirst + 1} days'),
      if (c.level > 0) healthName(c).v,
    ];
    return parts.join(' · ');
  }
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final bool on, enabled;
  final VoidCallback onTap;
  const _Toggle(this.icon, this.on, {required this.enabled, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.chip),
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.fast),
          width: 52,
          height: 44,
          decoration: BoxDecoration(
            color: on ? Palette.ochre : Palette.concreteDark,
            borderRadius: BorderRadius.circular(Radii.chip),
            border: Border.all(color: on ? Palette.ochre : Palette.paperDim.withValues(alpha: enabled ? 0.5 : 0.15)),
          ),
          child: Icon(icon, color: on ? Palette.ink : Palette.paperDim.withValues(alpha: enabled ? 1 : 0.3)),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ olay
class _Event extends StatefulWidget {
  final Game g;
  const _Event(this.g);
  @override
  State<_Event> createState() => _EventState();
}

class _EventState extends State<_Event> {
  @override
  void initState() {
    super.initState();
    // Günün bölümü kendiliğinden açılır (gün başına bir kez; kayda yazılır, sayfa yenilenince tekrar açılmaz).
    final g = widget.g;
    final id = episodeVideo(g);
    if (id == null || g.s.flags['epShown'] == g.s.day) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      gameStore.act((g) => g.s.flags['epShown'] = g.s.day);
      WatchVideoButton.open(context, id, g.event.title.v, autoClose: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final e = g.event;
    final opts = g.options;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      const TipBanner('event', Tips.event),
      ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: AspectRatio(aspectRatio: 2, child: BdImage(eventImage(e.id), placeholder: e.title.v, alignment: const Alignment(0, -0.4)))),
      if (episodeVideo(g) != null) ...[
        const SizedBox(height: 10),
        WatchVideoButton(episodeVideo(g)!, e.title.v, primary: g.s.flags['epShown'] != g.s.day, label: g.s.flags['epShown'] == g.s.day ? lang.pick('Bölümü yeniden izle', 'Watch the episode again') : null),
      ],
      const SizedBox(height: 14),
      Text(e.title.v, style: TextStyles.title),
      const SizedBox(height: 10),
      Text(e.text(g).v, style: TextStyles.body.copyWith(fontSize: 16)),
      const SizedBox(height: 18),
      Text(lang.pick('Ne yapacaksın?', 'What will you do?'), style: TextStyles.label),
      const SizedBox(height: 8),
      for (final o in opts)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _OptionButton(o, ok: o.ok(g)),
        ),
    ]);
  }
}

class _OptionButton extends StatelessWidget {
  final Opt o;
  final bool ok;
  const _OptionButton(this.o, {required this.ok});
  @override
  Widget build(BuildContext context) {
    final c = switch (o.key) { 'A' => Palette.ochre, 'B' => Palette.rust, 'C' => Palette.oliveLight, _ => Palette.paperDim };
    final fg = o.key == 'A' || o.key == 'C' ? Palette.ink : Palette.paper;
    return Opacity(
      opacity: ok ? 1 : 0.45,
      child: Material(
        color: ok ? c : Palette.concreteLight,
        borderRadius: BorderRadius.circular(Radii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.card),
          onTap: ok ? () => gameStore.act((g) => g.choose(o.key)) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: ok ? fg.withValues(alpha: 0.14) : Palette.concreteDark, border: Border.all(color: ok ? fg.withValues(alpha: 0.5) : Palette.paperDim.withValues(alpha: 0.3))),
                  child: Text(o.key, style: TextStyles.heading.copyWith(fontSize: 16, color: ok ? fg : Palette.paperDim)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(o.label.v, style: TextStyles.button.copyWith(color: ok ? fg : Palette.paper)),
                    if (!ok && o.hint != null) Text('${lang.pick('Gerekli', 'Needs')}: ${o.hint!.v}', style: TextStyles.bodyDim.copyWith(fontSize: 12)),
                  ]),
                ),
                if (!ok) const Icon(Icons.lock_outline, size: 18, color: Palette.paperDim) else Icon(Icons.arrow_forward, size: 20, color: fg.withValues(alpha: 0.8)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seçenek harfi (A/B/C) için küçük renkli yuvarlak.
class _KeyDot extends StatelessWidget {
  final String k;
  const _KeyDot(this.k);
  @override
  Widget build(BuildContext context) {
    final c = switch (k) { 'A' => Palette.ochre, 'B' => Palette.rust, 'C' => Palette.oliveLight, _ => Palette.paperDim };
    final fg = k == 'B' ? Palette.paper : Palette.ink;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      child: Text(k, style: TextStyles.heading.copyWith(fontSize: 15, color: fg)),
    );
  }
}

// ------------------------------------------------------------------ sonuç / gece
/// Sonuç ekranında gösterilecek seçim: (harf, etiket).
(String, String)? _chosenLabel(Game g) {
  final k = g.s.flags['chosen'] as String?;
  if (k == null) return null;
  try {
    return (k, g.options.firstWhere((o) => o.key == k).label.v);
  } catch (_) {
    return null;
  }
}

/// Hikâye gününde A/B seçildiyse oyuncu yüzdeleri kartı.
Widget? _crowdCard(Game g) {
  final day = g.s.day, k = g.s.flags['chosen'];
  if (g.s.eventId != storyDays[day] || (k != 'A' && k != 'B')) return null;
  String label(String key) => g.options.where((o) => o.key == key).map((o) => o.label.v).firstOrNull ?? key;
  return CrowdCard(key: ValueKey('crowd$day'), day: day, choice: k as String, labelA: label('A'), labelB: label('B'));
}

class _Lines extends StatelessWidget {
  final String heading, button, image;
  final List<T> lines;
  final VoidCallback onNext;
  final (String, String)? choice;
  /// Seçimin sonuç klibi (varsa "Sonucu izle" düğmesi çıkar).
  final String? video;
  final Widget? crowd;
  const _Lines({required this.heading, required this.lines, required this.button, required this.onNext, required this.image, this.choice, this.video, this.crowd});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(Radii.card),
        child: AspectRatio(
          aspectRatio: 3,
          child: ColorFiltered(colorFilter: const ColorFilter.mode(Color(0x66000000), BlendMode.darken), child: BdImage(image, alignment: const Alignment(0, -0.4))),
        ),
      ),
      const SizedBox(height: 14),
      if (choice != null) ...[
        Row(children: [
          _KeyDot(choice!.$1),
          const SizedBox(width: 10),
          Expanded(child: Text(lang.pick('Seçimin: ', 'You chose: ') + choice!.$2, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 10),
      ],
      if (video != null) ...[
        WatchVideoButton(video!, heading, label: lang.pick('Sonucu izle', 'Watch what happened')),
        const SizedBox(height: 10),
      ],
      PaperCard(lines, heading: lang.up(heading)),
      const SizedBox(height: 14),
      if (crowd != null) crowd!,
      const SizedBox(height: 4),
      PrimaryButton(button, icon: Icons.arrow_forward, onPressed: onNext),
    ]);
  }
}

// ------------------------------------------------------------------ akşam
class _Evening extends StatelessWidget {
  final Game g;
  const _Evening(this.g);
  @override
  Widget build(BuildContext context) {
    final s = g.s;
    final log = (s.flags['dayLog'] as List).map((t) => T.fromJson(t as Map)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      const TipBanner('evening', Tips.evening),
      Text(lang.up(lang.pick('Akşam', 'Evening')), style: TextStyles.title),
      const SizedBox(height: 4),
      Text(lang.pick('Günü bitirmeden önce aileyle ilgilen: moral, tedavi, keşif, tezgâh.', 'Before the day ends, look after the family: morale, care, scavenging, workbench.'), style: TextStyles.bodyDim),
      const SizedBox(height: 12),
      FamilyStrip(s),
      if (g.sideEvent != null) ...[
        const SizedBox(height: 14),
        _SideCard(g),
      ],
      if (g.offer != null) ...[
        const SizedBox(height: 14),
        _OfferCard(g),
      ],
      const SizedBox(height: 14),
      LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth - 10) / 2;
        final sick = s.present.where((c) => c.level >= 2).length;
        final morale = [...Game.moraleTable.keys, 'vitamins', 'hygiene_kit'].where((i) => s.n(i) > 0 && g.cannotUse(i) == null).length;
        final craftable = Game.recipes.keys.where((k) => g.cannotCraft(k) == null).length;
        final away = s.expeditions.length;
        final tiles = <Widget>[
          _ActionTile(Icons.mood, lang.pick('Moral', 'Morale'),
              morale > 0 ? lang.pick('$morale eşya kullanılabilir', '$morale items ready') : lang.pick('Kullanılabilir eşya yok', 'Nothing usable'),
              () => _sheet(context, _MoraleSheet(g)), active: morale > 0),
          _ActionTile(Icons.healing, lang.pick('Tedavi', 'Treat'),
              sick > 0 ? lang.pick('$sick kişi hasta ya da yaralı', '$sick sick or injured') : lang.pick('Herkes ayakta', 'Everyone is up'),
              () => _sheet(context, _TreatSheet(g)), badge: sick, active: sick > 0),
          _ActionTile(Icons.hiking, lang.pick('Keşif', 'Scavenge'),
              away > 0
                  ? lang.pick('$away kişi dışarıda', '$away out scavenging')
                  : !g.masked
                      ? lang.pick('Maskesiz: riskli', 'No mask: risky')
                      : lang.pick('Filtre: ${s.n('mask_filter')} keşif', 'Filters: ${s.n('mask_filter')} trips'),
              () => _sheet(context, _ExpeditionSheet(g)), active: away == 0),
          _ActionTile(Icons.handyman, lang.pick('Tezgâh', 'Workbench'),
              craftable > 0 ? lang.pick('$craftable tarif hazır', '$craftable recipes ready') : lang.pick('Malzeme eksik', 'Missing materials'),
              () => _sheet(context, _CraftSheet(g)), active: craftable > 0),
          if (s.broken.isNotEmpty)
            _ActionTile(Icons.build_circle_outlined, lang.pick('Tamir', 'Repair'), lang.pick('${s.broken.toSet().length} eşya bozuk', '${s.broken.toSet().length} items broken'),
                () => _sheet(context, _RepairSheet(g)), badge: s.broken.toSet().length, active: true),
        ];
        return Wrap(spacing: 10, runSpacing: 10, children: [for (final t in tiles) SizedBox(width: w, child: t)]);
      }),
      if (log.isNotEmpty) ...[
        const SizedBox(height: 14),
        PaperCard([for (final t in log) if (t.tr.isNotEmpty) t], heading: lang.up(lang.pick('Bugün', 'Today'))),
      ],
      const SizedBox(height: 18),
      PrimaryButton(lang.pick('Günü bitir', 'End the day'), icon: Icons.nightlight_round, color: Palette.rust, onPressed: () async {
        final ok = await confirmDialog(
          context,
          icon: Icons.nightlight_round,
          title: lang.pick('Gün bitsin mi?', 'End the day?'),
          body: lang.pick('Gece olacak. Açlık, hastalık ve geceki olaylar işlenecek; geri alınamaz.', 'Night falls. Hunger, illness and night events will play out; this can\'t be undone.'),
          yes: lang.pick('Günü bitir', 'End the day'),
          no: lang.pick('Biraz daha', 'Not yet'),
        );
        if (ok) gameStore.act((g) => g.endDay());
      }),
    ]);
  }
}

void _sheet(BuildContext context, Widget child) => showModalBottomSheet(
      context: context,
      backgroundColor: Palette.concrete,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ConstrainedBox(constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8), child: child),
    );

/// Akşam yan olayı: hikâyenin yanında küçük bir rastgele olay (seçimli).
class _SideCard extends StatelessWidget {
  final Game g;
  const _SideCard(this.g);
  @override
  Widget build(BuildContext context) {
    final e = g.sideEvent!;
    final opts = g.sideOptions();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.concreteLight,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: Palette.paper.withValues(alpha: 0.18)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.paper.withValues(alpha: 0.08)),
            child: const Icon(Icons.nights_stay_outlined, color: Palette.paper),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lang.up(lang.pick('Bu akşam', 'This evening')), style: TextStyles.label.copyWith(color: Palette.paperDim)),
              Text(e.title.v, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Text(g.sideText().v, style: TextStyles.body),
        const SizedBox(height: 12),
        for (final o in opts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: o.ok(g) ? 1 : 0.45,
              child: BdCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                onTap: o.ok(g) ? () => showLines(context, gameStore.act((g) => g.resolveSide(o.key))) : null,
                child: Row(children: [
                  _KeyDot(o.key),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(o.label.v, style: TextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                      if (!o.ok(g) && o.hint != null) Text(lang.pick('Gerekli: ', 'Needs: ') + o.hint!.v, style: TextStyles.bodyDim.copyWith(fontSize: 12)),
                    ]),
                  ),
                  Icon(o.ok(g) ? Icons.arrow_forward : Icons.lock_outline, size: 18, color: Palette.paperDim),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Akşam kapıya gelen takasçı: kim, ne istiyor, ne veriyor; Kabul / Pazarlık / Reddet.
class _OfferCard extends StatelessWidget {
  final Game g;
  const _OfferCard(this.g);
  @override
  Widget build(BuildContext context) {
    final o = g.offer!;
    final v = g.visitorOf(o['v'] as String);
    final give = o['give'] as String, get = o['get'] as String;
    final ok = g.canAffordOffer;
    final haggled = o['haggled'] == true;
    Widget side(String label, String id, int q, Color c) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: c.withValues(alpha: 0.45))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lang.up(label), style: TextStyles.label.copyWith(color: c, fontSize: 11)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(itemIcon(id), size: 18, color: catColor(id)),
                const SizedBox(width: 6),
                Expanded(child: Text('$q ${itemName(id).v}', style: TextStyles.body.copyWith(fontWeight: FontWeight.w700))),
              ]),
              if (unitOf(id) > 1) Text('${q * unitOf(id)} ${items[id]!.unitName!.v}', style: TextStyles.bodyDim.copyWith(fontSize: 12)),
            ]),
          ),
        );
    void act(String how) => showLines(context, gameStore.act((g) => g.resolveOffer(how)));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.concreteLight,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: Palette.ochre.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.ochre.withValues(alpha: 0.16)),
            child: const Icon(Icons.sensor_door_outlined, color: Palette.ochre),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lang.up(lang.pick('Kapıda takas', 'Trade at the hatch')), style: TextStyles.label.copyWith(color: Palette.ochre)),
              Text(v.name.v, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Text(v.intro.v, style: TextStyles.bodyDim.copyWith(fontStyle: FontStyle.italic)),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          side(lang.pick('Senden', 'You give'), give, o['giveQ'] as int, Palette.rust),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.swap_horiz, color: Palette.paperDim)),
          side(lang.pick('Sana', 'You get'), get, o['getQ'] as int, Palette.oliveLight),
        ]),
        if (!ok) ...[
          const SizedBox(height: 8),
          Text(lang.pick('Bu takas için elinizde yeterince yok.', 'You don\'t have enough for this trade.'), style: TextStyles.bodyDim.copyWith(color: Palette.crisis, fontSize: 13)),
        ],
        const SizedBox(height: 12),
        PrimaryButton(lang.pick('Kabul et', 'Accept'), icon: Icons.handshake_outlined, onPressed: ok ? () => act('accept') : null),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: SecondaryButton(haggled ? lang.pick('Pazarlık bitti', 'No more haggling') : lang.pick('Pazarlık et', 'Haggle'), icon: Icons.forum_outlined, onPressed: haggled ? null : () => act('haggle'))),
          const SizedBox(width: 8),
          Expanded(child: SecondaryButton(lang.pick('Reddet', 'Decline'), icon: Icons.close, onPressed: () => act('decline'))),
        ]),
      ]),
    );
  }
}

/// Akşam eylem kartı: ikon, başlık, durum satırı; yapılacak bir şey yoksa sönük.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label, status;
  final VoidCallback onTap;
  final int badge;
  final bool active;
  const _ActionTile(this.icon, this.label, this.status, this.onTap, {this.badge = 0, this.active = true});
  @override
  Widget build(BuildContext context) {
    return BdCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: active ? Palette.ochre.withValues(alpha: 0.35) : null,
      child: Row(children: [
        Badge(
          isLabelVisible: badge > 0,
          label: Text('$badge'),
          backgroundColor: Palette.crisis,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: active ? Palette.ochre.withValues(alpha: 0.16) : Palette.concreteDark),
            child: Icon(icon, size: 22, color: active ? Palette.ochre : Palette.paperDim),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(status, style: TextStyles.bodyDim.copyWith(fontSize: 12, color: active ? Palette.paperDim : Palette.paperDim.withValues(alpha: 0.7)), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
    );
  }
}

/// Alt sayfalarda ortak satır: başlık, açıklama, kilit nedeni.
class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final T? locked;
  final VoidCallback? onTap;
  final Color? color;
  const _Row({required this.icon, required this.title, this.sub, this.locked, this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: locked == null ? 1 : 0.5,
        child: BdCard(
          onTap: locked == null ? onTap : null,
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: color ?? Palette.olive, child: Icon(icon, size: 18, color: Palette.paper)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                if (sub != null) Text(sub!, style: TextStyles.bodyDim.copyWith(fontSize: 12)),
                if (locked != null) Text(locked!.v, style: TextStyles.bodyDim.copyWith(fontSize: 12, color: Palette.ochre)),
              ]),
            ),
            if (locked == null && onTap != null) const Icon(Icons.chevron_right, color: Palette.paperDim),
          ]),
        ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SheetFrame(this.title, this.children);
  @override
  Widget build(BuildContext context) {
    return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
      Text(title, style: TextStyles.title.copyWith(fontSize: 22)),
      const SizedBox(height: 8),
      Divider(color: Palette.paper.withValues(alpha: 0.08), height: 1),
      const SizedBox(height: 12),
      if (children.isEmpty) Text(lang.pick('Şu an yapılacak bir şey yok.', 'Nothing to do right now.'), style: TextStyles.bodyDim),
      ...children,
    ]);
  }
}

void _done(BuildContext context, List<T> out) {
  Navigator.of(context).pop();
  showLines(context, out);
}

class _MoraleSheet extends StatelessWidget {
  final Game g;
  const _MoraleSheet(this.g);
  @override
  Widget build(BuildContext context) {
    final ids = [...Game.moraleTable.keys, 'vitamins', 'hygiene_kit'].where((i) => g.s.n(i) > 0).toList();
    return _SheetFrame(lang.pick('Moral eşyası kullan', 'Use a morale item'), [
      for (final id in ids)
        _Row(
          icon: itemIcon(id),
          color: catColor(id),
          title: itemName(id).v,
          sub: _moraleSub(id),
          locked: g.cannotUse(id),
          onTap: () async {
            final need = id == 'vitamins' ? 1 : Game.usersFor(id);
            List<String> users = [];
            if (need > 0) {
              final picked = await _pickPeople(context, g, need, title: itemName(id).v);
              if (picked == null) return;
              users = picked;
            }
            if (!context.mounted) return;
            _done(context, gameStore.act((g) => g.useItem(id, users)));
          },
        ),
    ]);
  }

  String _moraleSub(String id) {
    if (id == 'vitamins') return lang.pick('Bir kişiye 7 gün hastalık riski yarıda', 'Halves one person\'s illness risk for 7 days');
    if (id == 'hygiene_kit') return lang.pick('5 gün hastalık riski −%10', 'Illness risk −10% for 5 days');
    final t = Game.moraleTable[id]!;
    final best = t.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final who = best.take(3).map((e) => '${nameOf(e.key).v} +${e.value}').join(', ');
    final n = Game.usersFor(id);
    return '${n == 2 ? lang.pick('2 kişi oynar · ', '2 players · ') : n == 1 ? lang.pick('1 kişi · ', '1 person · ') : lang.pick('herkes · ', 'everyone · ')}$who';
  }
}

Future<List<String>?> _pickPeople(BuildContext context, Game g, int n, {required String title}) {
  final sel = <String>{};
  return showDialog<List<String>>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => BdDialog(
        icon: Icons.group_outlined,
        title: title,
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(n == 1 ? lang.pick('Kim kullansın?', 'Who uses it?') : lang.pick('$n kişi seç (${sel.length}/$n)', 'Pick $n people (${sel.length}/$n)'), style: TextStyles.bodyDim),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in g.s.present)
              GestureDetector(
                onTap: () => set(() {
                  if (sel.contains(c.id)) {
                    sel.remove(c.id);
                  } else if (sel.length < n) {
                    sel.add(c.id);
                  } else if (n == 1) {
                    sel..clear()..add(c.id);
                  }
                }),
                child: AnimatedContainer(
                  duration: Motion.of(ctx, Motion.fast),
                  width: 80,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: sel.contains(c.id) ? Palette.ochre.withValues(alpha: 0.18) : Palette.concreteLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel.contains(c.id) ? Palette.ochre : Colors.transparent, width: 2),
                  ),
                  child: Column(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: AspectRatio(aspectRatio: 1, child: BdImage(charImage(c.id), placeholder: nameOf(c.id).v, alignment: const Alignment(0, -0.6)))),
                    const SizedBox(height: 4),
                    Text(nameOf(c.id).v, style: TextStyles.label.copyWith(color: Palette.paper, letterSpacing: 0.3)),
                  ]),
                ),
              ),
          ]),
        ]),
        actions: [
          PrimaryButton(lang.pick('Tamam', 'Done'), icon: Icons.check, onPressed: sel.length == n ? () => Navigator.pop(ctx, sel.toList()) : null),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: SecondaryButton(lang.pick('Vazgeç', 'Cancel'), onPressed: () => Navigator.pop(ctx))),
        ],
      ),
    ),
  );
}

class _TreatSheet extends StatelessWidget {
  final Game g;
  const _TreatSheet(this.g);
  @override
  Widget build(BuildContext context) {
    final sick = g.s.present.where((c) => c.level >= 1).toList();
    return _SheetFrame(lang.pick('Tedavi', 'Treatment'), [
      for (final c in sick) ...[
        Text('${nameOf(c.id).v} · ${healthName(c).v}', style: TextStyles.heading.copyWith(fontSize: 16)),
        const SizedBox(height: 6),
        for (final (how, icon, title, sub) in [
          ('kit', Icons.medical_services, lang.pick('İlk yardım çantası', 'First aid kit'), lang.pick('Selin varken 2 kademe, yoksa 1 · kalan ${g.s.n('first_aid_kit')}', '2 levels with Selin, else 1 · ${g.s.n('first_aid_kit')} left')),
          ('pills', Icons.medication, lang.pick('Ateş düşürücü', 'Fever pills'), lang.pick('Hasta → Yorgun · kalan ${g.s.n('fever_pills')}', 'Sick → Tired · ${g.s.n('fever_pills')} left')),
          ('care', Icons.volunteer_activism, lang.pick('Selin\'in bakımı', 'Selin\'s care'), lang.pick('Çantasız %30 · günde bir', '30% without kit · once a day')),
        ])
          _Row(icon: icon, title: title, sub: sub, locked: g.cannotTreat(c.id, how), color: Palette.category('medical'), onTap: () => _done(context, gameStore.act((g) => g.treat(c.id, how)))),
        const SizedBox(height: 8),
      ],
    ]);
  }
}

class _ExpeditionSheet extends StatefulWidget {
  final Game g;
  const _ExpeditionSheet(this.g);
  @override
  State<_ExpeditionSheet> createState() => _ExpeditionSheetState();
}

class _ExpeditionSheetState extends State<_ExpeditionSheet> {
  String? who;
  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final s = g.s;
    final ids = s.chars.values.where((c) => c.alive).map((c) => c.id).toList();
    return _SheetFrame(lang.pick('Keşfe gönder', 'Send out scavenging'), [
      if (g.masked)
        Text(lang.pick('Gaz maskesi ve bir filtre kullanılır. 1–3 gün sürer. Kalan filtre: ${s.n('mask_filter')} keşif.', 'Uses the gas mask and one filter. Takes 1–3 days. Filters left: ${s.n('mask_filter')} trips.'), style: TextStyles.bodyDim)
      else
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Palette.crisis.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: Palette.crisis.withValues(alpha: 0.5))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.masks_outlined, color: Palette.crisis),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                !s.has('gas_mask')
                    ? lang.pick('Gaz maskesi yok. Maskesiz gidilebilir ama dönen kişi yaklaşık yarı yarıya hastalanır. 1–3 gün sürer.', 'No gas mask. You can go without one, but whoever goes has roughly a coin-flip chance of falling ill. Takes 1–3 days.')
                    : lang.pick('Filtre kalmadı. Maskesiz gidilebilir ama dönen kişi yaklaşık yarı yarıya hastalanır. 1–3 gün sürer.', 'No filters left. You can go without, but whoever goes has roughly a coin-flip chance of falling ill. Takes 1–3 days.'),
                style: TextStyles.body.copyWith(fontSize: 13),
              ),
            ),
          ]),
        ),
      const SizedBox(height: 10),
      if (who == null)
        for (final id in ids)
          _Row(icon: Icons.person, title: nameOf(id).v, sub: _skill(id), locked: g.cannotSend(id), onTap: () => setState(() => who = id))
      else ...[
        Text('${nameOf(who!).v} →', style: TextStyles.heading),
        const SizedBox(height: 8),
        for (final l in locations)
          _Row(
            icon: Icons.place,
            color: Palette.olive,
            title: l.name.v,
            sub: '${l.pool.toSet().take(5).map((i) => itemName(i).v).join(', ')}\n${_risk(l)}',
            onTap: () => _done(context, gameStore.act((g) => g.sendExpedition(who!, l.id))),
          ),
        TextButton(onPressed: () => setState(() => who = null), child: Text(lang.pick('← Kişiyi değiştir', '← Change person'))),
      ],
    ]);
  }

  String _skill(String id) => switch (id) {
        'kemal' => lang.pick('Tamirci: hırdavatçıda radyo parçası bulur', 'Handyman: finds radio parts at the hardware store'),
        'selin' => lang.pick('Hemşire: hastanede avantajlı', 'Nurse: has the edge at the hospital'),
        'defne' => lang.pick('Çevik: daha hızlı döner, ganimet +%10', 'Nimble: back sooner, +10% loot'),
        'can' => lang.pick('15. günden sonra', 'From day 15'),
        _ => '',
      };

  String _risk(Location l) {
    final r = l.infected + l.missing;
    return r >= 10 ? lang.pick('Risk: çok yüksek', 'Risk: very high') : r >= 5 ? lang.pick('Risk: yüksek', 'Risk: high') : r < 0 ? lang.pick('Risk: düşük', 'Risk: low') : lang.pick('Risk: orta', 'Risk: medium');
  }
}

class _CraftSheet extends StatelessWidget {
  final Game g;
  const _CraftSheet(this.g);
  @override
  Widget build(BuildContext context) {
    return _SheetFrame(lang.pick('Kemal\'in tezgâhı', 'Kemal\'s workbench'), [
      for (final e in Game.recipes.entries)
        _Row(icon: Icons.handyman, title: e.value.name.v, sub: e.value.desc.v, locked: g.cannotCraft(e.key), color: Palette.category('tool'), onTap: () => _done(context, gameStore.act((g) => g.craft(e.key)))),
    ]);
  }
}

class _RepairSheet extends StatelessWidget {
  final Game g;
  const _RepairSheet(this.g);
  @override
  Widget build(BuildContext context) {
    return _SheetFrame(lang.pick('Tamir', 'Repair'), [
      for (final id in g.s.broken.toSet())
        _Row(
          icon: itemIcon(id),
          title: itemName(id).v,
          sub: switch (g.repairPlan(id)) {
            null => null,
            final p => '${(p.p * 100).round()}% · ${p.tape ? lang.pick('koli bandı harcanır', 'uses duct tape') : lang.pick('Kemal', 'Kemal')}',
          },
          locked: g.cannotRepair(id),
          color: Palette.rust,
          onTap: () => _done(context, gameStore.act((g) => g.repair(id))),
        ),
    ]);
  }
}

class _InventorySheet extends StatelessWidget {
  final Game g;
  const _InventorySheet(this.g);
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: InventoryPanel(g)),
        ),
      );
}

/// Envanter: kategoriye göre gruplu liste. Geniş ekranda sağ panelde, telefonda alt sayfada.
class InventoryPanel extends StatelessWidget {
  final Game g;
  const InventoryPanel(this.g, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = g.s;
    const groups = [
      ('food', 'Yiyecek ve su', 'Food & water'),
      ('light', 'Işık', 'Light'),
      ('med', 'Sağlık', 'Medical'),
      ('tool', 'Alet ve ekipman', 'Tools & gear'),
      ('defense', 'Savunma', 'Defence'),
      ('comfort', 'Moral', 'Morale'),
      ('special', 'Özel', 'Special'),
    ];
    final extras = <String>[
      if (s.flags['lamp'] == true) lang.pick('Teneke lamba', 'Tin-can lamp'),
      if (s.flags['insulation'] == true) lang.pick('Kapı yalıtımı', 'Hatch insulation'),
      if (s.flags['cat'] == true) lang.pick('Kedi: Pilot', 'Cat: Pilot'),
      if ((s.flags['meals'] as int? ?? 0) > 0) lang.pick('Pişmiş makarna: ${s.flags['meals']} öğün', 'Cooked pasta: ${s.flags['meals']} meals'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.backpack_outlined, color: Palette.ochre, size: 20),
        const SizedBox(width: 8),
        Text(lang.pick('Envanter', 'Inventory'), style: TextStyles.title.copyWith(fontSize: 20)),
      ]),
      for (final (cat, tr, en) in groups)
        if (items.keys.any((i) => items[i]!.cat == cat && s.n(i) > 0)) ...[
          const SizedBox(height: 12),
          Text(lang.up(lang.pick(tr, en)), style: TextStyles.label),
          const SizedBox(height: 4),
          for (final id in items.keys.where((i) => items[i]!.cat == cat && s.n(i) > 0))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Icon(itemIcon(id), size: 16, color: s.broken.contains(id) ? Palette.crisis : catColor(id).withValues(alpha: 1)),
                const SizedBox(width: 8),
                Expanded(child: Text(itemName(id).v, style: TextStyles.body.copyWith(fontSize: 14, color: s.broken.contains(id) ? Palette.paperDim : Palette.paper))),
                if (s.broken.contains(id)) Text(lang.pick('bozuk ', 'broken '), style: TextStyles.label.copyWith(color: Palette.crisis, fontSize: 11)),
                Text(itemCount(s, id), style: TextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
              ]),
            ),
        ],
      if (extras.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(lang.up(lang.pick('Sığınakta', 'In the bunker')), style: TextStyles.label),
        const SizedBox(height: 4),
        for (final x in extras)
          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.check, size: 16, color: Palette.oliveLight), const SizedBox(width: 8), Text(x, style: TextStyles.body.copyWith(fontSize: 14))])),
      ],
      if (s.expeditions.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(lang.up(lang.pick('Dışarıda', 'Out scavenging')), style: TextStyles.label),
        for (final e in s.expeditions)
          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text('${nameOf(e['char'] as String).v} → ${locationOf(e['loc'] as String).name.v}', style: TextStyles.body.copyWith(fontSize: 14))),
      ],
    ]);
  }
}

// ------------------------------------------------------------------ son
class _End extends StatelessWidget {
  final Game g;
  const _End(this.g);
  @override
  Widget build(BuildContext context) {
    final s = g.s;
    final e = endings[s.ending] ?? endings['silence']!;
    final members = g.members;
    final alive = members.where((c) => c.alive).map((c) => nameOf(c.id).v).toList();
    final lost = g.lost.map((c) => nameOf(c.id).v).toList();
    final emirLeft = s.flags['emirLeft'] == true;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
      ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: AspectRatio(aspectRatio: 2, child: BdImage(gameImage(e.good ? 'ending_good' : 'ending_quiet')))),
      const SizedBox(height: 16),
      Text(lang.up(e.title.v), style: TextStyles.display.copyWith(color: e.good ? Palette.ochre : Palette.paper)),
      const SizedBox(height: 12),
      PaperCard([endingText(g)]),
      const SizedBox(height: 16),
      BdCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lang.pick('Dayanılan gün: ${s.day} / ${Game.lastDay}', 'Days survived: ${s.day} / ${Game.lastDay}'), style: TextStyles.heading.copyWith(fontSize: 16)),
          const SizedBox(height: 4),
          Text(lang.pick('Hayatta kalan: ${alive.length} / ${members.length}', 'Survived: ${alive.length} / ${members.length}'), style: TextStyles.heading.copyWith(fontSize: 16)),
          const SizedBox(height: 4),
          Text(lang.pick('Hayatta kalanlar: ', 'Survivors: ') + (alive.isEmpty ? '—' : alive.join(', ')), style: TextStyles.body),
          if (lost.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(lang.pick('Kaybedilenler: ', 'Lost: ') + lost.join(', '), style: TextStyles.bodyDim),
          ],
          if (emirLeft) ...[
            const SizedBox(height: 2),
            Text(lang.pick('Emir babasıyla gitti.', 'Emir left with his father.'), style: TextStyles.bodyDim),
          ],
        ]),
      ),
      const SizedBox(height: 18),
      if (canShareImage) ...[
        PrimaryButton(lang.pick('Sonunu paylaş', 'Share your ending'), icon: Icons.ios_share, onPressed: () => ShareCardDialog.open(context, g, gameImage(e.good ? 'ending_good' : 'ending_quiet'))),
        const SizedBox(height: 10),
      ],
      SecondaryButton(lang.pick('Yeni oyun', 'New game'), icon: Icons.restart_alt, onPressed: () => canOpenHouseRaid ? openHouseRaid(lang.value) : gameStore.newGame()),
      const SizedBox(height: 10),
      SecondaryButton(lang.pick('Ana ekran', 'Home'), icon: Icons.home_outlined, onPressed: () => Navigator.of(context).maybePop()),
    ]);
  }
}

// ------------------------------------------------------------------ video
/// Klibi tam ekran oynatıcıda açar. Video bitince "Devam" ile oyuna dönülür.
class WatchVideoButton extends StatelessWidget {
  final String id, title;
  final String? label;
  final bool primary;
  const WatchVideoButton(this.id, this.title, {super.key, this.label, this.primary = false});

  void _open(BuildContext context) => open(context, id, title);

  /// [autoClose]: video bitince "Devam" sormadan geri döner (kendiliğinden açılan bölüm).
  static Future<void> open(BuildContext context, String id, String title, {bool autoClose = false}) {
    progress.watch(id);
    return Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PlayerScreen(
          titleTr: title,
          titleEn: title,
          media: videoMedia(id),
          skipCloses: true,
          autoClose: autoClose,
          decision: (ctx) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(width: 240, child: PrimaryButton(lang.pick('Devam', 'Continue'), icon: Icons.arrow_forward, onPressed: () => Navigator.of(ctx).pop())),
            ),
          ),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final text = label ?? lang.pick('Bölümü izle', 'Watch the episode');
    return primary
        ? PrimaryButton(text, icon: Icons.play_circle_fill, onPressed: () => _open(context))
        : SecondaryButton(text, icon: Icons.play_circle_outline, onPressed: () => _open(context));
  }
}
