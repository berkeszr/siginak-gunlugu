// Sığınak Günlüğü — telefonda çalışan oyun motorunun temel tipleri.
// Saf Dart (Flutter'a bağlı değil): test ve simülasyon doğrudan `dart run` ile çalışır.

/// İki dilli metin.
class T {
  final String tr, en;
  const T(this.tr, this.en);
  T operator +(T o) => T('$tr ${o.tr}', '$en ${o.en}');
  T fill(Map<String, T> v) {
    var a = tr, b = en;
    v.forEach((k, x) { a = a.replaceAll('{$k}', x.tr); b = b.replaceAll('{$k}', x.en); });
    return T(a, b);
  }
  Map<String, String> toJson() => {'tr': tr, 'en': en};
  static T fromJson(Map j) => T(j['tr'] as String, j['en'] as String);
}

/// Kayda yazılabilen, tekrar üretilebilir rastgele sayı üreteci (MINSTD).
/// Web'de de aynı sonucu verir (çarpım 2^53 altında kalır).
class Rng {
  int seed;
  Rng(int s) : seed = (s.abs() % 2147483646) + 1;
  int _next() => seed = (seed * 48271) % 2147483647;
  /// [0,1)
  double next() => (_next() - 1) / 2147483646;
  bool chance(num p) => next() < p;
  int range(int lo, int hi) => lo + (next() * (hi - lo + 1)).floor().clamp(0, hi - lo);
  E pick<E>(List<E> l) => l[(next() * l.length).floor().clamp(0, l.length - 1)];
}

const family = ['kemal', 'selin', 'defne', 'can'];

/// Sağlık kademeleri: 0 Sağlıklı · 1 Yorgun · 2 Hasta/Yaralı · 3 Kritik · 4 Ölü/Kayıp
class Char {
  final String id;
  int level = 0;
  String? ailment; // 'sick' | 'injured'
  int hunger = 0, thirst = 0; // son yemek/sudan beri geçen gece
  int sanity = 80;
  int crisisDays = 0;
  bool away = false; // keşifte
  bool gone = false; // ayrıldı ya da kayboldu (ölü sayılır)
  int goodNights = 0, sickNights = 0, critNights = 0;
  int vitaminsUntil = -1, noTalkUntil = -1, quarantineUntil = -1;
  bool fedToday = false, wateredToday = false;
  Map<String, int> moraleLast = {}; // eşya → son kullanım günü

  Char(this.id, {this.sanity = 80});

  bool get alive => level < 4 && !gone;
  bool get present => alive && !away;
  bool get crisis => sanity < 15;
  String get band => sanity >= 70 ? 'calm' : sanity >= 40 ? 'tense' : sanity >= 15 ? 'breaking' : 'crisis';
  bool get isKid => id == 'can' || id == 'emir';
  void addSanity(num d) => sanity = (sanity + d).round().clamp(0, 100);
  void worsen([String ail = 'sick']) {
    if (level >= 4) return;
    if (level < 2) { level = 2; ailment = ail; } else { level++; }
    goodNights = 0;
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'level': level, 'ailment': ailment, 'hunger': hunger, 'thirst': thirst, 'sanity': sanity,
        'crisisDays': crisisDays, 'away': away, 'gone': gone, 'goodNights': goodNights, 'sickNights': sickNights,
        'critNights': critNights, 'vitaminsUntil': vitaminsUntil, 'noTalkUntil': noTalkUntil,
        'quarantineUntil': quarantineUntil, 'fedToday': fedToday, 'wateredToday': wateredToday, 'moraleLast': moraleLast,
      };
  Char.fromJson(Map j)
      : id = j['id'] as String,
        level = j['level'] as int,
        ailment = j['ailment'] as String?,
        hunger = j['hunger'] as int,
        thirst = j['thirst'] as int,
        sanity = j['sanity'] as int,
        crisisDays = j['crisisDays'] as int,
        away = j['away'] as bool,
        gone = j['gone'] as bool,
        goodNights = j['goodNights'] as int,
        sickNights = j['sickNights'] as int,
        critNights = j['critNights'] as int,
        vitaminsUntil = j['vitaminsUntil'] as int,
        noTalkUntil = j['noTalkUntil'] as int,
        quarantineUntil = j['quarantineUntil'] as int,
        fedToday = j['fedToday'] as bool,
        wateredToday = j['wateredToday'] as bool,
        moraleLast = Map<String, int>.from(j['moraleLast'] as Map);
}

/// Oyunun tamamı tek nesnede; JSON'a yazılıp okunur (otomatik kayıt).
class GameState {
  int day = 0;
  /// intro · morning · event · result · evening · night · ended
  String phase = 'intro';
  Rng rng;
  Map<String, Char> chars = {for (final id in family) id: Char(id)};
  Map<String, int> inv = {};
  Map<String, dynamic> flags = {};
  List<Map<String, dynamic>> expeditions = []; // {char, loc, back}
  List<Map<String, dynamic>> pending = []; // gecikmeli sonuçlar {day, kind, ...}
  List<String> broken = []; // bozuk eşyalar
  Map<String, int> eventUses = {}, eventLast = {};
  String? eventId; // bugünkü olay
  Map<String, dynamic> eventData = {}; // olaya özel (örn. hurdacı takasları)
  List<T> morning = [], result = [], night = [];
  String? ending;

  GameState(int seed) : rng = Rng(seed);

  int n(String item) => inv[item] ?? 0;
  bool has(String item, [int k = 1]) => n(item) >= k && !broken.contains(item);
  void add(String item, int k) {
    inv[item] = (n(item) + k).clamp(0, 999);
    if (inv[item] == 0) { inv.remove(item); broken.remove(item); }
  }
  bool take(String item, [int k = 1]) {
    if (n(item) < k) return false;
    add(item, -k);
    return true;
  }

  Iterable<Char> get alive => chars.values.where((c) => c.alive);
  List<Char> get present => chars.values.where((c) => c.present).toList();
  Char? here(String id) {
    final c = chars[id];
    return c != null && c.present ? c : null;
  }

  Map<String, dynamic> toJson() => {
        'v': 1, 'day': day, 'phase': phase, 'seed': rng.seed,
        'chars': chars.map((k, v) => MapEntry(k, v.toJson())),
        'inv': inv, 'flags': flags, 'expeditions': expeditions, 'pending': pending, 'broken': broken,
        'eventUses': eventUses, 'eventLast': eventLast, 'eventId': eventId, 'eventData': eventData,
        'morning': morning.map((t) => t.toJson()).toList(),
        'result': result.map((t) => t.toJson()).toList(),
        'night': night.map((t) => t.toJson()).toList(),
        'ending': ending,
      };

  static GameState fromJson(Map j) {
    final s = GameState(1)
      ..day = j['day'] as int
      ..phase = j['phase'] as String
      ..chars = (j['chars'] as Map).map((k, v) => MapEntry(k as String, Char.fromJson(v as Map)))
      ..inv = Map<String, int>.from(j['inv'] as Map)
      ..flags = Map<String, dynamic>.from(j['flags'] as Map)
      ..expeditions = List<Map<String, dynamic>>.from((j['expeditions'] as List).map((e) => Map<String, dynamic>.from(e as Map)))
      ..pending = List<Map<String, dynamic>>.from((j['pending'] as List).map((e) => Map<String, dynamic>.from(e as Map)))
      ..broken = List<String>.from(j['broken'] as List)
      ..eventUses = Map<String, int>.from(j['eventUses'] as Map)
      ..eventLast = Map<String, int>.from(j['eventLast'] as Map)
      ..eventId = j['eventId'] as String?
      ..eventData = Map<String, dynamic>.from(j['eventData'] as Map)
      ..morning = (j['morning'] as List).map((t) => T.fromJson(t as Map)).toList()
      ..result = (j['result'] as List).map((t) => T.fromJson(t as Map)).toList()
      ..night = (j['night'] as List).map((t) => T.fromJson(t as Map)).toList()
      ..ending = j['ending'] as String?;
    s.rng.seed = j['seed'] as int;
    return s;
  }
}
