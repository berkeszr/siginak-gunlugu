// Gün 0 "Son dakikalar": Kemal evin odalarını gezip sığınağa eşya taşır.
// Süre işleyen sayaç yok; her oda gezisinin dakika bedeli var. Oda içerikleri her oyunda farklı.
import 'engine.dart';

class Room {
  final String id;
  final T name, flavor;
  final int cost;
  /// (eşya, miktar, her oyunda kesin var mı)
  final List<(String, int, bool)> pool;
  const Room(this.id, this.name, this.cost, this.flavor, this.pool);
}

const scavengeMinutes = 12;
const handsPerTrip = 4;

const rooms = <Room>[
  Room('kitchen', T('Mutfak', 'Kitchen'), 2, T('Kemal dolapları tek tek açtı. Konserveler kendilerini seçtirmeyi bekliyordu.', 'Kemal flung the cupboards open. The cans were waiting to be chosen.'), [
    ('canned', 4, true), ('canned', 4, true), ('canned', 4, false), ('water', 4, true), ('water', 4, true), ('water', 4, false),
    ('pasta', 1, false), ('matches', 5, false), ('lighter', 1, false), ('cat_food', 1, false), ('candles', 2, false),
  ]),
  Room('bathroom', T('Banyo', 'Bathroom'), 1, T('Ecza dolabının aynasında Kemal kendi yüzünü gördü. Görmezden geldi.', 'In the cabinet mirror Kemal saw his own face. He ignored it.'), [
    ('first_aid_kit', 3, false), ('fever_pills', 1, true), ('hygiene_kit', 1, false), ('disinfectant', 1, false), ('vitamins', 1, false), ('water', 2, false),
  ]),
  Room('living', T('Salon', 'Living room'), 2, T('Televizyon hâlâ kırmızı ekranda aynı cümleyi tekrarlıyordu.', 'The TV was still repeating the same sentence on a red screen.'), [
    ('radio', 1, false), ('chess_set', 1, true), ('playing_cards', 1, false), ('photo_album', 1, true), ('storybook', 1, false), ('blanket', 1, false), ('candles', 2, false),
  ]),
  Room('defne', T('Defne\'nin odası', 'Defne\'s room'), 1, T('Duvarda posterler, yerde kıyafet dağı. Kemal ilk kez bu odaya izinsiz girdi.', 'Posters on the wall, a mountain of clothes on the floor. Kemal entered without permission for the first time.'), [
    ('guitar', 1, false), ('magazine', 3, true), ('walkie', 1, false), ('map', 1, false), ('flashlight', 1, false),
  ]),
  Room('garage', T('Garaj', 'Garage'), 3, T('Garaj kapısı gıcırdadı. Dışarıda sis kalınlaşıyordu.', 'The garage door creaked. Outside, the fog was thickening.'), [
    ('gas_mask', 1, true), ('mask_filter', 6, true), ('mask_filter', 6, false), ('toolbox', 1, true), ('flashlight', 1, true), ('batteries', 6, false),
    ('duct_tape', 1, false), ('padlock', 1, false), ('axe', 1, false), ('rifle', 1, false), ('rope', 1, false), ('camp_stove', 1, false), ('hazmat_suit', 1, false), ('rat_trap', 1, false),
  ]),
];

Room roomOf(String id) => rooms.firstWhere((r) => r.id == id);

/// Kalan vakte göre anlatıcı cümlesi (rakam yok).
T timeLine(int min) => min >= 10
    ? const T('Sirenler uzakta. Henüz.', 'The sirens are far off. For now.')
    : min >= 7
        ? const T('Sokakta öksürük sesleri. Gri sis bahçe duvarına dayandı.', 'Coughing in the street. The grey fog has reached the garden wall.')
        : min >= 4
            ? const T('Selin kapağın başından bağırıyor: "Kemal, acele et!"', 'Selin is shouting from the hatch: "Kemal, hurry!"')
            : min >= 1
                ? const T('Sis bahçeye girdi. Bir tur daha, belki.', 'The fog is in the garden. One more run, maybe.')
                : const T('Vakit doldu.', 'Time\'s up.');

extension Scavenge on Game {
  Map<String, dynamic> get scav => s.flags['scav'] as Map<String, dynamic>;
  int get minutesLeft => scav['min'] as int;

  /// Gün 0 hikâyesinden sonra: odaları bu oyuna özel doldurur.
  void startScavenge() {
    final out = <String, List<Map<String, dynamic>>>{};
    for (final room in rooms) {
      out[room.id] = [
        for (final (id, q, sure) in room.pool)
          if (sure || r.chance(0.6)) {'id': id, 'qty': q},
      ];
    }
    s.inv = {};
    s.flags['scav'] = {'min': scavengeMinutes, 'rooms': out, 'log': []};
    s.phase = 'scavenge';
  }

  List<Map<String, dynamic>> roomItems(String room) =>
      List<Map<String, dynamic>>.from(((scav['rooms'] as Map)[room] as List).map((e) => Map<String, dynamic>.from(e as Map)));

  bool canVisit(String room) => minutesLeft >= roomOf(room).cost && roomItems(room).isNotEmpty;

  /// Bir oda gezisi: en fazla [handsPerTrip] eşya. Dakika düşer; vakit biterse kapak kapanır.
  List<T> takeFrom(String room, List<int> picks) {
    final rm = roomOf(room);
    if (!canVisit(room)) return [const T('Oraya gidecek vakit yok.', 'No time to go there.')];
    final list = roomItems(room);
    final sel = picks.toSet().where((i) => i >= 0 && i < list.length).take(handsPerTrip).toList()..sort();
    final out = <T>[rm.flavor];
    for (final i in sel.reversed) {
      final e = list.removeAt(i);
      s.add(e['id'] as String, e['qty'] as int);
      final u = unitOf(e['id'] as String);
      final shown = u > 1 ? ((e['qty'] as int) / u).ceil() : e['qty'];
      out.add(T('+$shown ${itemName(e['id'] as String).tr}', '+$shown ${itemName(e['id'] as String).en}'));
      if (e['id'] == 'flashlight') {
        s.add('batteries', 3); // fenerin içinde bir pil (3 gece)
        out.add(const T('(içinde bir pil var: 3 gece)', '(one battery inside: 3 nights)'));
      }
    }
    if (sel.isEmpty) out.add(const T('Eli boş döndü. Vakit gitti.', 'He came back empty-handed. Time lost.'));
    (scav['rooms'] as Map)[room] = list;
    scav['min'] = minutesLeft - rm.cost;
    (scav['log'] as List).addAll(out.map((t) => t.toJson()));
    if (!rooms.any((x) => canVisit(x.id))) finishScavenge();
    return out;
  }

  /// Kapak kapanır: dededen kalanlar + kişisel eşyalar eklenir, Gün 1 başlar.
  void finishScavenge() {
    // Bölüm 6.1: dededen kalanlar (kova, 2 mum, hayatta kalma kitabı, battaniye) + Havuç + günlük
    for (final (id, q) in const [('bucket', 1), ('candles', 2), ('survival_guide', 1), ('blanket', 1), ('havuc', 1), ('diary', 1)]) {
      s.add(id, q);
    }
    s.flags['scavMinutesLeft'] = minutesLeft;
    s.flags.remove('scav');
    beginDay1();
  }
}
