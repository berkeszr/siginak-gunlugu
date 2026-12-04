import 'core.dart';

/// Eşya kataloğu. [unit] > 1 ise envanterdeki sayı "kullanım/şarj" demektir
/// (örn. 1 pil = 3 gece, 1 filtre = 3 keşif, 1 ilk yardım çantası = 3 kullanım).
class ItemDef {
  final String id, cat; // food · light · med · tool · defense · comfort · special
  final T name;
  final int unit;
  final T? unitName;
  const ItemDef(this.id, this.cat, this.name, {this.unit = 1, this.unitName});
}

const _night = T('gece', 'nights'), _use = T('kullanım', 'uses'), _trip = T('keşif', 'trips'), _read = T('okuma', 'reads');

const items = <String, ItemDef>{
  'canned': ItemDef('canned', 'food', T('Konserve', 'Canned food')),
  'water': ItemDef('water', 'food', T('Su şişesi', 'Water bottle')),
  'pasta': ItemDef('pasta', 'food', T('Makarna', 'Pasta')),
  'flashlight': ItemDef('flashlight', 'light', T('El feneri', 'Flashlight')),
  'batteries': ItemDef('batteries', 'light', T('Pil', 'Batteries'), unit: 3, unitName: _night),
  'candles': ItemDef('candles', 'light', T('Mum', 'Candles')),
  'lighter': ItemDef('lighter', 'light', T('Çakmak', 'Lighter')),
  'matches': ItemDef('matches', 'light', T('Kibrit', 'Matches'), unit: 5, unitName: _use),
  'radio': ItemDef('radio', 'tool', T('Radyo', 'Radio')),
  'first_aid_kit': ItemDef('first_aid_kit', 'med', T('İlk yardım çantası', 'First aid kit'), unit: 3, unitName: _use),
  'fever_pills': ItemDef('fever_pills', 'med', T('Ateş düşürücü', 'Fever pills')),
  'vitamins': ItemDef('vitamins', 'med', T('Vitamin', 'Vitamins')),
  'disinfectant': ItemDef('disinfectant', 'med', T('Dezenfektan', 'Disinfectant')),
  'hygiene_kit': ItemDef('hygiene_kit', 'med', T('Hijyen kiti', 'Hygiene kit')),
  'gas_mask': ItemDef('gas_mask', 'tool', T('Gaz maskesi', 'Gas mask')),
  'mask_filter': ItemDef('mask_filter', 'tool', T('Maske filtresi', 'Mask filter'), unit: 3, unitName: _trip),
  'hazmat_suit': ItemDef('hazmat_suit', 'tool', T('Koruyucu tulum', 'Hazmat suit')),
  'toolbox': ItemDef('toolbox', 'tool', T('Alet çantası', 'Toolbox')),
  'duct_tape': ItemDef('duct_tape', 'tool', T('Koli bandı', 'Duct tape')),
  'camp_stove': ItemDef('camp_stove', 'tool', T('Kamp ocağı', 'Camp stove')),
  'map': ItemDef('map', 'tool', T('Harita', 'Town map')),
  'walkie': ItemDef('walkie', 'tool', T('Telsiz', 'Walkie-talkie')),
  'rope': ItemDef('rope', 'tool', T('Halat', 'Rope')),
  'bucket': ItemDef('bucket', 'tool', T('Kova', 'Bucket')),
  'rat_trap': ItemDef('rat_trap', 'tool', T('Fare kapanı', 'Rat trap')),
  'radio_parts': ItemDef('radio_parts', 'tool', T('Radyo parçaları', 'Radio parts')),
  'empty_can': ItemDef('empty_can', 'tool', T('Boş konserve kutusu', 'Empty can')),
  'padlock': ItemDef('padlock', 'defense', T('Asma kilit', 'Padlock')),
  'axe': ItemDef('axe', 'defense', T('Balta', 'Axe')),
  'rifle': ItemDef('rifle', 'defense', T('Av tüfeği', 'Hunting rifle')),
  'ammo_box': ItemDef('ammo_box', 'defense', T('Fişek kutusu', 'Ammo box')),
  'flare': ItemDef('flare', 'defense', T('İşaret fişeği', 'Signal flare')),
  'blanket': ItemDef('blanket', 'comfort', T('Battaniye', 'Blankets')),
  'chess_set': ItemDef('chess_set', 'comfort', T('Satranç', 'Chess set')),
  'playing_cards': ItemDef('playing_cards', 'comfort', T('İskambil', 'Playing cards')),
  'magazine': ItemDef('magazine', 'comfort', T('Dergi', 'Magazine'), unit: 3, unitName: _read),
  'storybook': ItemDef('storybook', 'comfort', T('Masal kitabı', 'Storybook')),
  'survival_guide': ItemDef('survival_guide', 'comfort', T('Hayatta kalma kitabı', 'Survival guide')),
  'guitar': ItemDef('guitar', 'comfort', T('Gitar', 'Guitar')),
  'photo_album': ItemDef('photo_album', 'comfort', T('Fotoğraf albümü', 'Photo album')),
  'diary': ItemDef('diary', 'special', T('Defter ve kalem', 'Diary & pen')),
  'havuc': ItemDef('havuc', 'special', T('Havuç', 'Carrot')),
  'cat_food': ItemDef('cat_food', 'special', T('Kedi maması', 'Cat food')),
  'grandpa_diary': ItemDef('grandpa_diary', 'special', T('Dedenin günlüğü', 'Grandpa\'s diary')),
};

/// Sayıları kullanım/şarj olarak tutulan eşyalar için "1 adet" kaç birim.
int unitOf(String id) => items[id]?.unit ?? 1;
T itemName(String id) => items[id]?.name ?? T(id, id);

/// Her gece %3 aşınan (bozulabilen) ekipman.
const wearable = ['flashlight', 'radio', 'gas_mask', 'toolbox', 'camp_stove', 'walkie', 'padlock', 'lighter'];

/// Karakter adları (Emir yalnızca E09'da içeri alınırsa).
const charNames = <String, T>{
  'kemal': T('Kemal', 'Kemal'),
  'selin': T('Selin', 'Selin'),
  'defne': T('Defne', 'Defne'),
  'can': T('Can', 'Can'),
  'emir': T('Emir', 'Emir'),
};
T nameOf(String id) => charNames[id] ?? T(id, id);

/// Keşif yerleri (Bölüm 6.2 + 11c).
class Location {
  final String id;
  final T name;
  final List<String> pool;
  final int maxItems, infected, missing, empty;
  const Location(this.id, this.name, this.pool, {this.maxItems = 3, this.infected = 0, this.missing = 0, this.empty = 0});
}

const locations = <Location>[
  Location('market', T('Market', 'Grocery store'), ['canned', 'canned', 'canned', 'water', 'water', 'water', 'pasta', 'cat_food', 'matches'], maxItems: 4),
  Location('pharmacy', T('Eczane', 'Pharmacy'), ['fever_pills', 'vitamins', 'disinfectant', 'hygiene_kit'], infected: 5),
  Location('hospital', T('Hastane', 'Hospital'), ['first_aid_kit', 'fever_pills', 'hazmat_suit', 'disinfectant', 'mask_filter', 'gas_mask'], infected: 10, missing: 2),
  Location('hardware', T('Hırdavatçı', 'Hardware store'), ['batteries', 'duct_tape', 'padlock', 'rope', 'matches', 'radio_parts', 'rat_trap', 'camp_stove', 'gas_mask', 'mask_filter']),
  Location('houses', T('Komşu evleri', 'Neighbours\' houses'), ['playing_cards', 'storybook', 'blanket', 'magazine', 'guitar', 'photo_album', 'walkie', 'gas_mask', 'canned', 'canned', 'water', 'water', 'water'], maxItems: 4, infected: -3, empty: 5),
  Location('school', T('Okul', 'School'), ['map', 'diary', 'storybook', 'candles'], maxItems: 2, infected: -3),
];
Location locationOf(String id) => locations.firstWhere((l) => l.id == id);
