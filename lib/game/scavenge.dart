// Gün 0 "Son dakikalar": Kemal evin odalarını gezip sığınağa eşya taşır.
// Sayaç ve dakika yok: 5 odadan toplam [carryLimit] eşya alınır, sonra sığınağa inilir.
// Eşyalar odada geri bırakılabilir. Oda içerikleri her oyunda farklı.
import 'engine.dart';

class Room {
  final String id;
  final T name, flavor;
  /// (eşya, miktar, her oyunda kesin var mı)
  final List<(String, int, bool)> pool;
  const Room(this.id, this.name, this.flavor, this.pool);
}

/// Gün 0'da bütün odalardan toplam taşınabilecek eşya sayısı.
const carryLimit = 10;
/// Zor modda Gün 0 sınırı.
const carryLimitHard = 8;

const rooms = <Room>[
  Room('kitchen', T('Mutfak', 'Kitchen'), T('Kemal dolapları tek tek açtı. Konserveler kendilerini seçtirmeyi bekliyordu.', 'Kemal flung the cupboards open. The cans were waiting to be chosen.'), [
    ('canned', 4, true), ('canned', 4, true), ('canned', 4, false), ('water', 4, true), ('water', 4, true), ('water', 4, false),
    ('pasta', 1, false), ('matches', 5, false), ('lighter', 1, false), ('cat_food', 1, false), ('candles', 2, false),
  ]),
  Room('bathroom', T('Banyo', 'Bathroom'), T('Ecza dolabının aynasında Kemal kendi yüzünü gördü. Görmezden geldi.', 'In the cabinet mirror Kemal saw his own face. He ignored it.'), [
    ('first_aid_kit', 3, false), ('fever_pills', 1, true), ('hygiene_kit', 1, false), ('disinfectant', 1, false), ('vitamins', 1, false), ('water', 2, false),
  ]),
  Room('living', T('Salon', 'Living room'), T('Televizyon hâlâ kırmızı ekranda aynı cümleyi tekrarlıyordu.', 'The TV was still repeating the same sentence on a red screen.'), [
    ('radio', 1, false), ('chess_set', 1, true), ('playing_cards', 1, false), ('photo_album', 1, true), ('storybook', 1, false), ('blanket', 1, false), ('candles', 2, false),
  ]),
  Room('defne', T('Defne\'nin odası', 'Defne\'s room'), T('Duvarda posterler, yerde kıyafet dağı. Kemal ilk kez bu odaya izinsiz girdi.', 'Posters on the wall, a mountain of clothes on the floor. Kemal entered without permission for the first time.'), [
    ('guitar', 1, false), ('magazine', 3, true), ('walkie', 1, false), ('map', 1, false), ('flashlight', 1, false),
  ]),
  Room('garage', T('Garaj', 'Garage'), T('Garaj kapısı gıcırdadı. Dışarıda sis kalınlaşıyordu.', 'The garage door creaked. Outside, the fog was thickening.'), [
    ('gas_mask', 1, true), ('mask_filter', 6, true), ('mask_filter', 6, false), ('toolbox', 1, true), ('flashlight', 1, true), ('batteries', 6, false),
    ('duct_tape', 1, false), ('padlock', 1, false), ('axe', 1, false), ('rifle', 1, false), ('rope', 1, false), ('camp_stove', 1, false), ('hazmat_suit', 1, false), ('rat_trap', 1, false),
  ]),
];

Room roomOf(String id) => rooms.firstWhere((r) => r.id == id);

/// Taşınan eşya sayısına göre anlatıcı cümlesi.
T carryLine(int n, [int limit = carryLimit]) => n == 0
    ? const T('Sirenler uzakta. Henüz.', 'The sirens are far off. For now.')
    : n < 4
        ? const T('Sokakta öksürük sesleri. Gri sis bahçe duvarına dayandı.', 'Coughing in the street. The grey fog has reached the garden wall.')
        : n < 7
            ? const T('Selin kapağın başından bağırıyor: "Kemal, acele et!"', 'Selin is shouting from the hatch: "Kemal, hurry!"')
            : n < limit
                ? const T('Sis bahçeye girdi. Bir şey daha, belki iki.', 'The fog is in the garden. One more thing, maybe two.')
                : const T('Kollar dolu. Kapağa!', 'Arms full. To the hatch!');

extension Scavenge on Game {
  Map<String, dynamic> get scav => s.flags['scav'] as Map<String, dynamic>;

  /// Taşınanlar: {room, id, qty}, alınma sırasıyla.
  List<Map<String, dynamic>> get carried =>
      List<Map<String, dynamic>>.from(((scav['taken'] ??= <dynamic>[]) as List).map((e) => Map<String, dynamic>.from(e as Map)));
  int get carriedCount => carried.length;
  /// Bu oyunun Gün 0 sınırı (zor modda daha az).
  int get carryCap => s.flags['hard'] == true ? carryLimitHard : carryLimit;
  bool get armsFull => carriedCount >= carryCap;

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
    s.flags['scav'] = {'rooms': out, 'taken': <dynamic>[]};
    s.phase = 'scavenge';
  }

  List<Map<String, dynamic>> roomItems(String room) =>
      List<Map<String, dynamic>>.from(((scav['rooms'] as Map)[room] as List).map((e) => Map<String, dynamic>.from(e as Map)));

  /// Odadan bir eşya al. Kollar doluysa alınmaz.
  bool takeItem(String room, int index) {
    if (armsFull) return false;
    final list = roomItems(room);
    if (index < 0 || index >= list.length) return false;
    final e = list.removeAt(index);
    s.add(e['id'] as String, e['qty'] as int);
    (scav['rooms'] as Map)[room] = list;
    (scav['taken'] as List).add({'room': room, 'id': e['id'], 'qty': e['qty']});
    return true;
  }

  /// Taşınan bir eşyayı geldiği odaya geri bırak.
  void putBack(int takenIndex) {
    final taken = scav['taken'] as List;
    if (takenIndex < 0 || takenIndex >= taken.length) return;
    final e = Map<String, dynamic>.from(taken.removeAt(takenIndex) as Map);
    s.add(e['id'] as String, -(e['qty'] as int));
    final room = e['room'] as String;
    (scav['rooms'] as Map)[room] = [...roomItems(room), {'id': e['id'], 'qty': e['qty']}];
  }

  /// Tanıtım sitesinde seçilen eşyalar (oda, havuzdaki sıra). Odalar tam havuzla doldurulur,
  /// seçilenler alınır ve kapak kapanır. Geçersiz ya da tekrar eden seçim yok sayılır; en fazla [carryCap].
  void loadCarry(List<(String, int)> picks) {
    s.inv = {};
    s.flags['scav'] = {
      'rooms': {for (final room in rooms) room.id: [for (final (id, q, _) in room.pool) {'id': id, 'qty': q}]},
      'taken': <dynamic>[],
    };
    final seen = <String>{};
    final valid = picks
        .where((p) => rooms.any((r) => r.id == p.$1) && p.$2 >= 0 && p.$2 < roomOf(p.$1).pool.length && seen.add('${p.$1}.${p.$2}'))
        .take(carryCap)
        .toList()
      // Aynı odada sıra kaymasın: büyük sıradan küçüğe al.
      ..sort((a, b) => a.$1 == b.$1 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1));
    for (final (room, i) in valid) {
      takeItem(room, i);
    }
    finishScavenge();
  }

  /// Kapak kapanır: dededen kalanlar + kişisel eşyalar eklenir, Gün 1 başlar.
  void finishScavenge() {
    if (s.has('flashlight')) s.add('batteries', 3); // fenerin içinde bir pil (3 gece)
    // Bölüm 6.1: dededen kalanlar (kova, 2 mum, hayatta kalma kitabı, battaniye) + Havuç + günlük
    for (final (id, q) in const [('bucket', 1), ('candles', 2), ('survival_guide', 1), ('blanket', 1), ('havuc', 1), ('diary', 1)]) {
      s.add(id, q);
    }
    s.flags['scavCarried'] = carriedCount;
    s.flags.remove('scav');
    // Gün 0 videosundaki gibi: masada iki yığın kaldı, yalnızca birine vakit var (choosePack → Gün 1).
    s.phase = 'pack';
  }
}
