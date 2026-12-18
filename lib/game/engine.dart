// Sığınak Günlüğü — telefonda çalışan oyun motoru.
// Kurallar: proje dosyası Bölüm 5–7, sayılar Bölüm 11c (denge paketi) ile güncel.
import 'core.dart';
import 'offers.dart';
import 'items.dart';
import 'events.dart';
import 'story.dart';
import 'texts.dart';

export 'core.dart';
export 'items.dart';

/// Olay seçeneği. [ok] false ise buton kilitli görünür, [hint] nedenini söyler.
class Opt {
  final String key;
  final T label;
  final T? hint;
  final bool Function(Game g)? req;
  final void Function(Game g) run;
  const Opt(this.key, this.label, this.run, {this.hint, this.req});
  bool ok(Game g) => req == null || req!(g);
}

class Ev {
  final String id;
  final T title;
  final T Function(Game g) text;
  final bool Function(Game g) when;
  final List<Opt> Function(Game g) options;
  final void Function(Game g)? prepare;
  final int maxUses, cooldown, weight;
  final bool forcedOnly;
  final String? image; // assets/game/<image>.jpg (yoksa yer tutucu)
  const Ev(this.id, this.title, this.text, this.options,
      {this.when = _always, this.prepare, this.maxUses = 2, this.cooldown = 10, this.weight = 10, this.forcedOnly = false, this.image});
}

bool _always(Game g) => true;

class Game {
  final GameState s;
  Game(this.s);

  /// Sabit hikâye 20 gün sürer (story.dart). Konvoy 20. günün olayıdır (S20).
  static const lastDay = 20;

  Rng get r => s.rng;

  /// Zor mod (ilk oyun bitince açılır): Gün 0'da 8 eşya, günlük akıl sağlığı kaybı +2,
  /// hastalık riski ×1.3, konvoy için 1 kurtarma bilgisi daha.
  bool get hard => s.flags['hard'] == true;
  int get day => s.day;
  final List<T> _out = [];
  void say(T t) => _out.add(t);

  // ------------------------------------------------------------ kurulum
  static Game newGame(int seed, {bool hard = false}) {
    final s = GameState(seed);
    // Bölüm 6.1 başlangıç + 11c (6 mum, 2 pil = 6 gece, 4 filtre = 12 keşif)
    s.inv = {
      'canned': 12, 'water': 12, 'flashlight': 1, 'batteries': 6, 'gas_mask': 1, 'mask_filter': 12, 'toolbox': 1,
      'chess_set': 1, 'havuc': 1, 'diary': 1, 'bucket': 1, 'candles': 6, 'survival_guide': 1, 'blanket': 1,
    };
    s.flags = {'rescue': 0, 'zula': 0, 'nextTrader': 5, 'forced': [], 'dayLog': [], 'usedToday': [], if (hard) 'hard': true};
    for (final c in s.chars.values) {
      c.moraleLast['any'] = 0;
    }
    return Game(s);
  }

  /// Gün 0 sonu: A "Haber paketi" ya da B "Bakım paketi".
  void choosePack(String k) {
    if (k == 'A') {
      s.add('radio', 1); s.add('canned', 4); s.add('playing_cards', 1);
    } else {
      s.add('first_aid_kit', 3); s.add('water', 4); s.add('magazine', 3);
    }
    s.flags['pack'] = k;
    s.day = 1;
    _startDay();
  }

  /// "Son dakikalar" turu bittiğinde Gün 1'i başlatır (bkz. scavenge.dart).
  void beginDay1() {
    s.day = 1;
    _startDay();
  }

  // ------------------------------------------------------------ yardımcılar (olaylar kullanır)
  Ev get event => events[s.eventId]!;
  List<Opt> get options => event.options(this);
  bool working(String item) => s.has(item);
  bool get radioOn => working('radio');
  bool get lightAvailable => working('flashlight') && s.n('batteries') > 0;
  Char? able(String id) {
    final c = s.here(id);
    return c != null && c.level < 3 ? c : null;
  }
  bool get selinCanTreat {
    final c = able('selin');
    if (c != null && !c.crisis) return true;
    // E73: Selin'den ilk yardım öğrenen Defne, Selin yokken bakım yapabilir
    final d = able('defne');
    return s.flags['defneMedic'] == true && d != null && !d.crisis;
  }

  void gain(String item, int k) {
    if (k <= 0) return;
    s.add(item, k);
    final u = unitOf(item);
    final shown = u > 1 ? (k / u).ceil() : k;
    say(T('+$shown ${itemName(item).tr}', '+$shown ${itemName(item).en}'));
  }

  void lose(String item, int k) {
    final had = s.n(item);
    if (had <= 0) return;
    final x = k > had ? had : k;
    s.add(item, -x);
    final u = unitOf(item);
    final shown = u > 1 ? (x / u).ceil() : x;
    say(T('−$shown ${itemName(item).tr}', '−$shown ${itemName(item).en}'));
  }

  void sanity(String id, num d) => s.here(id)?.addSanity(d);
  void sanityAll(num d, {String? except}) {
    for (final c in s.present) {
      if (c.id != except) c.addSanity(d);
    }
  }

  /// Rastgele [k] taşınabilir eşya kaybolur (yemek ve kişisel eşya hariç).
  void loseRandom(int k) {
    for (var i = 0; i < k; i++) {
      final pool = s.inv.keys.where((x) => !['havuc', 'diary', 'grandpa_diary', 'empty_can'].contains(x)).toList();
      if (pool.isEmpty) return;
      final x = r.pick(pool);
      lose(x, x == 'canned' || x == 'water' ? 2 : unitOf(x));
    }
  }

  void sicken(Char c, {String ail = 'sick'}) {
    if (!c.alive) return;
    final before = c.level;
    c.worsen(ail);
    if (c.level != before) {
      say(ail == 'sick'
          ? T('${nameOf(c.id).tr} hastalandı.', '${nameOf(c.id).en} fell ill.')
          : T('${nameOf(c.id).tr} yaralandı.', '${nameOf(c.id).en} got hurt.'));
    }
  }

  /// Bir sonraki sabah bu olayı zorla (veriyle birlikte; aynı olay iki kez sıraya girebilir).
  void force(String id, [Map<String, dynamic>? data]) => (s.flags['forced'] as List).add({'id': id, ...?data});

  void pend(int atDay, String kind, [Map<String, dynamic> data = const {}]) =>
      s.pending.add({'day': atDay, 'kind': kind, ...data});

  /// Hikâye zinciri: [inDays] gün sonra [event] zorunlu olay olarak gelir.
  void chain(String event, int inDays, [Map<String, dynamic> data = const {}]) => pend(s.day + inDays - 1, 'chain', {'event': event, ...data});

  /// Aynı olay tekrar çıktığında farklı metin: kaçıncı kez çıktığına göre seçer.
  T vary(String id, List<T> texts) => texts[((s.eventUses[id] ?? 1) - 1 + (s.flags['zula'] as int? ?? 0)) % texts.length];

  // ------------------------------------------------------------ sabah
  void _startDay() {
    _out.clear();
    s.result = [];
    s.eventData = {};
    (s.flags['usedToday'] as List).clear();
    s.flags['repaired'] = [];
    for (final c in s.chars.values) {
      c.fedToday = false;
      c.wateredToday = false;
    }
    morningLines(this);
    for (final e in s.expeditions) {
      final c = s.chars[e['char']]!;
      say(s.has('walkie')
          ? T('${nameOf(c.id).tr} dışarıda. Telsizden sesi geliyor: Gün ${e['back']} dönecek.', '${nameOf(c.id).en} is out. Their voice crackles on the walkie: back on day ${e['back']}.')
          : T('${nameOf(c.id).tr} hâlâ dışarıda.', '${nameOf(c.id).en} is still out there.'));
    }
    final id = _pickEvent();
    s.eventId = id;
    s.eventData.addAll(_forcedData);
    s.eventUses[id] = (s.eventUses[id] ?? 0) + 1;
    s.eventLast[id] = s.day;
    events[id]!.prepare?.call(this);
    rollOffer(); // akşam kapıya takasçı gelebilir (offers.dart)
    _rollSide();
    s.morning = List.of(_out);
    s.phase = 'morning';
  }

  Map<String, dynamic> _forcedData = {};
  bool _usable(Ev e) => e.when(this) && (s.eventUses[e.id] ?? 0) < e.maxUses && e.options(this).where((o) => o.ok(this)).length >= 2;

  /// Günün ana olayı: sabit hikâye (story.dart). Takvim dışı bir günde eski rastgele seçime düşer.
  String _pickEvent() {
    _forcedData = {};
    final story = storyDays[s.day];
    if (story != null) return story;
    return _pickRandom() ?? 'E00';
  }

  /// Akşam yan olayı ihtimali (gün 2'den itibaren, perdeye göre).
  static const sideChance = [0.0, 0.45, 0.5, 0.55, 0.45];

  /// Rastgele olay: önce bekleyen zincir olayları, sonra ağırlıklı havuz. Hikâyenin kullandığı olaylar çıkmaz.
  String? _pickRandom() {
    final forced = s.flags['forced'] as List;
    while (forced.isNotEmpty) {
      final f = Map<String, dynamic>.from(forced.removeAt(0) as Map);
      final id = f.remove('id') as String;
      final e = events[id];
      if (e != null && !storySources.contains(id) && e.when(this) && (f['char'] == null || s.chars[f['char']]?.alive == true)) {
        _forcedData = f;
        return id;
      }
    }
    final cands = events.values
        .where((e) => !e.forcedOnly && !storySources.contains(e.id) && !e.id.startsWith('S') && _usable(e) && s.day - (s.eventLast[e.id] ?? -99) >= e.cooldown)
        .toList();
    if (cands.isEmpty) return null;
    final total = cands.fold<int>(0, (a, e) => a + e.weight);
    var x = r.next() * total;
    for (final e in cands) {
      x -= e.weight;
      if (x < 0) return e.id;
    }
    return cands.last.id;
  }

  // ------------------------------------------------------------ paylaştırma
  /// Önerilen dağılım: "gün aşırı" kuralı; önce hasta ve çocuklar. Kıtlıkta Selin payını verir.
  ({Set<String> food, Set<String> water}) suggestRation() {
    final ppl = s.present..sort((a, b) => _need(b).compareTo(_need(a)));
    Set<String> pick(int stock, bool Function(Char) needs) {
      final out = <String>{};
      final want = ppl.where(needs).toList();
      if (want.length > stock && want.any((c) => c.id == 'selin')) {
        want.removeWhere((c) => c.id == 'selin');
        want.add(s.chars['selin']!);
      }
      for (final c in want) {
        if (out.length >= stock) break;
        out.add(c.id);
      }
      return out;
    }
    final foodStock = foodAvailable();
    return (
      food: pick(foodStock, (c) => c.hunger >= (c.isKid ? 1 : 2) || c.level >= 2),
      water: pick(s.n('water'), (c) => c.thirst >= 2 || c.level >= 2),
    );
  }

  int _need(Char c) => c.level * 10 + c.hunger + c.thirst + (c.isKid ? 2 : 0) - (c.id == 'selin' ? 1 : 0);

  int foodAvailable() => s.n('canned') + (s.flags['meals'] as int? ?? 0) + (s.has('camp_stove') && s.n('pasta') > 0 && (s.has('lighter') || s.n('matches') > 0) ? 4 * s.n('pasta') : 0);

  void applyRation(Set<String> food, Set<String> water) {
    _out.clear();
    for (final id in food) {
      final c = s.here(id);
      if (c == null) continue;
      if (!_takeMeal()) break;
      if (c.id == 'can' && c.crisis && r.chance(0.5)) {
        say(const T('Can tabağını Havuç\'a itti. Yemedi.', 'Jan pushed his bowl towards Carrot. He didn\'t eat.'));
        s.add('canned', 1);
        continue;
      }
      if ((s.flags['spoiled'] as int? ?? 0) > 0) {
        s.flags['spoiled'] = (s.flags['spoiled'] as int) - 1;
        if (r.chance(0.4)) sicken(c);
      }
      c.fedToday = true;
    }
    for (final id in water) {
      final c = s.here(id);
      if (c == null || !s.take('water')) continue;
      c.wateredToday = true;
    }
    _log(_out);
    s.phase = 'event';
  }

  bool _takeMeal() {
    final meals = s.flags['meals'] as int? ?? 0;
    if (s.take('canned')) {
      if (s.n('empty_can') < 3) s.add('empty_can', 1);
      return true;
    }
    if (meals > 0) {
      s.flags['meals'] = meals - 1;
      return true;
    }
    final fire = s.has('lighter') || s.n('matches') > 0;
    if (s.has('camp_stove') && fire && s.n('pasta') > 0 && s.take('water')) {
      s.take('pasta');
      if (!s.has('lighter')) s.take('matches');
      s.flags['meals'] = 3;
      say(const T('Selin makarna pişirdi: dört öğün, bir şişe su.', 'Selin cooked pasta: four meals, one bottle of water.'));
      return true;
    }
    return false;
  }

  void _log(List<T> l) => (s.flags['dayLog'] as List).addAll(l.map((t) => t.toJson()));

  // ------------------------------------------------------------ olay
  void choose(String key) {
    final o = options.firstWhere((o) => o.key == key);
    if (!o.ok(this)) throw StateError('option locked');
    _out.clear();
    o.run(this);
    s.flags['chosen'] = key;
    s.result = List.of(_out);
    s.phase = 'result';
  }

  void finishResult() => s.phase = s.ending != null ? 'ended' : 'evening';

  // ------------------------------------------------------------ akşam yan olayı
  /// Hikâyenin yanında, bazı akşamlar küçük bir rastgele olay (eski 120 olaylık havuzdan).
  /// Ana olayın verisini (eventData) bozmamak için kendi verisi [sideData] ile çalışır.
  void _rollSide() {
    s.flags.remove('side');
    s.flags.remove('sideData');
    if (s.day < 2 || s.day >= lastDay) return;
    final pending = (s.flags['forced'] as List).isNotEmpty;
    if (!pending && !r.chance(sideChance[actOf(s.day)])) return;
    final saved = s.eventData;
    s.eventData = {};
    final id = _pickRandom();
    if (id != null) {
      s.eventData = {..._forcedData};
      events[id]!.prepare?.call(this);
      s.flags['side'] = id;
      s.flags['sideData'] = Map<String, dynamic>.from(s.eventData);
      s.eventUses[id] = (s.eventUses[id] ?? 0) + 1;
      s.eventLast[id] = s.day;
    }
    s.eventData = saved;
    _forcedData = {};
  }

  Ev? get sideEvent => s.flags['side'] == null ? null : events[s.flags['side']];

  R _withSide<R>(R Function() f) {
    final saved = s.eventData;
    s.eventData = Map<String, dynamic>.from(s.flags['sideData'] as Map? ?? const {});
    try {
      return f();
    } finally {
      s.eventData = saved;
    }
  }

  T sideText() => _withSide(() => sideEvent!.text(this));
  List<Opt> sideOptions() => _withSide(() => sideEvent!.options(this));

  /// Yan olayın seçeneği: sonuç satırları döner, günün kaydına eklenir.
  List<T> resolveSide(String key) {
    final e = sideEvent;
    if (e == null) return const [];
    return _withSide(() {
      final o = e.options(this).firstWhere((o) => o.key == key);
      if (!o.ok(this)) return const <T>[];
      _out.clear();
      o.run(this);
      final res = List.of(_out);
      _out.clear();
      _log(res);
      s.flags.remove('side');
      s.flags.remove('sideData');
      return res;
    });
  }

  // ------------------------------------------------------------ akşam eylemleri
  static const moraleTable = <String, Map<String, int>>{
    'chess_set': {'kemal': 15, 'selin': 5, 'defne': 15, 'can': 10, 'emir': 10},
    'playing_cards': {'kemal': 10, 'selin': 10, 'defne': 10, 'can': 10, 'emir': 10},
    'magazine': {'kemal': 3, 'selin': 5, 'defne': 10, 'emir': 3},
    'storybook': {'selin': 5, 'can': 15, 'emir': 10},
    'survival_guide': {'kemal': 5},
    'guitar': {'kemal': 10, 'selin': 10, 'defne': 15, 'can': 10, 'emir': 10},
    'photo_album': {'kemal': 20, 'selin': 20, 'defne': 20, 'can': 20, 'emir': 20},
  };
  static const favourites = <String, List<String>>{
    'kemal': ['chess_set', 'survival_guide'],
    'selin': ['photo_album'],
    'defne': ['chess_set', 'magazine', 'guitar'],
    'can': ['storybook'],
  };

  /// Kaç kişi seçilmeli (0 = orada olan herkes).
  static int usersFor(String item) => switch (item) { 'chess_set' => 2, 'magazine' => 1, 'survival_guide' => 1, _ => 0 };

  T? cannotUse(String item) {
    if (!moraleTable.containsKey(item) && !['vitamins', 'hygiene_kit'].contains(item)) return const T('Bu eşya burada kullanılmaz.', 'Not usable here.');
    if (!s.has(item)) return const T('Eşya yok ya da bozuk.', 'Missing or broken.');
    if ((s.flags['usedToday'] as List).contains(item)) return const T('Bugün zaten kullanıldı.', 'Already used today.');
    return null;
  }

  List<T> useItem(String item, List<String> users) {
    _out.clear();
    final why = cannotUse(item);
    if (why != null) { say(why); return List.of(_out); }
    final d = s.day;
    if (item == 'vitamins') {
      final c = s.here(users.isEmpty ? 'can' : users.first);
      if (c == null) return [];
      s.take('vitamins');
      c.vitaminsUntil = d + 7;
      say(T('${nameOf(c.id).tr} vitamin aldı: 7 gün hastalık riski yarıda.', '${nameOf(c.id).en} took vitamins: illness risk halved for 7 days.'));
    } else if (item == 'hygiene_kit') {
      s.take('hygiene_kit');
      s.flags['hygieneUntil'] = d + 5;
      say(const T('Herkes yıkandı. Sığınak beş gün boyunca biraz daha az koktu.', 'Everyone washed. The bunker smelled slightly better for five days.'));
    } else {
      final table = moraleTable[item]!;
      final group = usersFor(item) == 0 ? s.present.map((c) => c.id).toList() : users;
      for (final id in group) {
        final c = s.here(id);
        if (c == null) continue;
        var v = (table[id] ?? (usersFor(item) > 0 ? 2 : 0)).toDouble();
        if (d - (c.moraleLast[item] ?? -99) < 2) v /= 2;
        if (c.crisis && (favourites[id] ?? const []).contains(item)) v *= 2;
        c.addSanity(v);
        c.moraleLast[item] = d;
        c.moraleLast['any'] = d;
        if (v > 0) say(T('${nameOf(id).tr} +${v.round()}', '${nameOf(id).en} +${v.round()}'));
      }
      if (item == 'magazine') s.take('magazine');
      if (item == 'photo_album') s.take('photo_album');
      if (item == 'guitar') s.flags['guitarNight'] = d;
      say(moraleFlavor(item));
    }
    (s.flags['usedToday'] as List).add(item);
    _log(_out);
    return List.of(_out);
  }

  /// Tedavi: 'kit' (Selin varken 2 kademe), 'pills' (Hasta → Yorgun), 'care' (Selin, çantasız %30, günde bir).
  T? cannotTreat(String id, String how) {
    final c = s.here(id);
    if (c == null || c.level == 0) return const T('Tedaviye gerek yok.', 'No treatment needed.');
    if (how == 'kit' && s.n('first_aid_kit') < 1) return const T('İlk yardım çantası yok.', 'No first aid kit.');
    if (how == 'pills' && (s.n('fever_pills') < 1 || c.ailment != 'sick' || c.level < 2)) return const T('Ateş düşürücü yalnızca hastaya.', 'Fever pills only help the sick.');
    if (how == 'care') {
      if (!selinCanTreat) return const T('Selin bakım yapabilecek durumda değil.', 'Selin can\'t give care right now.');
      if (s.flags['careDay'] == s.day) return const T('Selin bugün zaten bakım yaptı.', 'Selin already gave care today.');
      if (c.level < 2) return const T('Yorgunluk dinlenmeyle geçer.', 'Tiredness passes with rest.');
    }
    return null;
  }

  List<T> treat(String id, String how) {
    _out.clear();
    final why = cannotTreat(id, how);
    if (why != null) return [why];
    final c = s.here(id)!;
    final nm = nameOf(id);
    int heal = 0;
    if (how == 'kit') {
      s.take('first_aid_kit');
      heal = selinCanTreat ? 2 : 1;
    } else if (how == 'pills') {
      s.take('fever_pills');
      heal = c.level - 1;
    } else {
      s.flags['careDay'] = s.day;
      heal = r.chance(0.3) ? 1 : 0;
    }
    if (heal <= 0) {
      say(T('Selin bütün gece ${nm.tr}\'in başında bekledi. Bir şey değişmedi.', 'Selin sat with ${nm.en} all night. Nothing changed.'));
    } else {
      c.level = (c.level - heal).clamp(0, 3);
      c.critNights = 0;
      c.sickNights = 0;
      if (c.level < 2) c.ailment = null;
      say(T('${nm.tr} toparlanıyor: ${healthName(c).tr}.', '${nm.en} is recovering: ${healthName(c).en}.'));
    }
    _log(_out);
    return List.of(_out);
  }

  static const recipes = <String, ({List<String> needs, T name, T desc})>{
    'radio': (needs: ['radio_parts'], name: T('Radyo', 'Radio'), desc: T('Radyo parçaları → çalışan radyo', 'Radio parts → working radio')),
    'insulation': (needs: ['duct_tape', 'blanket'], name: T('Kapı yalıtımı', 'Hatch insulation'), desc: T('Koli bandı + battaniye → hastalık riski −%10', 'Duct tape + blanket → illness risk −10%')),
    'lamp': (needs: ['candles', 'empty_can'], name: T('Teneke lamba', 'Tin-can lamp'), desc: T('Mum + boş kutu → karanlık gece cezası kalkar', 'Candle + empty can → no more dark nights')),
  };

  T? cannotCraft(String id) {
    if (!s.has('toolbox')) return const T('Çalışan bir alet çantası gerekir.', 'Needs a working toolbox.');
    if (s.present.where((c) => !c.isKid && c.level < 3).isEmpty) return const T('Tezgâhta çalışacak kimse yok.', 'Nobody fit to work.');
    if (id == 'insulation' && s.flags['insulation'] == true) return const T('Zaten yapıldı.', 'Already done.');
    if (id == 'lamp' && s.flags['lamp'] == true) return const T('Zaten yapıldı.', 'Already done.');
    for (final n in recipes[id]!.needs) {
      if (s.n(n) < 1) return T('Eksik: ${itemName(n).tr}', 'Missing: ${itemName(n).en}');
    }
    return null;
  }

  List<T> craft(String id) {
    _out.clear();
    final why = cannotCraft(id);
    if (why != null) return [why];
    for (final n in recipes[id]!.needs) {
      s.take(n);
    }
    switch (id) {
      case 'radio': s.add('radio', 1); say(const T('Kemal parçaları birleştirdi. Radyo cızırdadı, sonra konuştu.', 'Kemal pieced it together. The radio crackled, then spoke.'));
      case 'insulation': s.flags['insulation'] = true; say(const T('Kapak artık rüzgâr sızdırmıyor.', 'The hatch no longer lets the wind in.'));
      case 'lamp': s.flags['lamp'] = true; say(const T('Teneke lamba yandı. Zayıf ama inatçı bir ışık.', 'The tin-can lamp is lit. Weak, but stubborn.'));
    }
    sanity('kemal', 10);
    _log(_out);
    return List.of(_out);
  }

  /// Tamir: Kemal + çalışan alet çantası %90 · Kemal doğaçlama (alet çantası bozuksa) %50 · koli bandıyla herkes %70.
  ({double p, bool tape, bool kemal})? repairPlan(String item) {
    if (!s.broken.contains(item)) return null;
    final k = able('kemal') != null;
    if (k && s.has('toolbox') && item != 'toolbox') return (p: 0.9, tape: false, kemal: true);
    if (s.n('duct_tape') > 0) return (p: 0.7, tape: true, kemal: k);
    if (k) return (p: 0.5, tape: false, kemal: true);
    return null;
  }

  T? cannotRepair(String item) {
    if (!s.broken.contains(item)) return const T('Bozuk değil.', 'Not broken.');
    if ((s.flags['repaired'] as List? ?? const []).contains(item)) return const T('Bugün denendi.', 'Already tried today.');
    if (repairPlan(item) == null) return const T('Kemal ya da koli bandı gerekir.', 'Needs Kemal or duct tape.');
    return null;
  }

  List<T> repair(String item) {
    _out.clear();
    final why = cannotRepair(item);
    if (why != null) return [why];
    final plan = repairPlan(item)!;
    if (plan.tape) s.take('duct_tape');
    (s.flags['repaired'] ??= []).add(item);
    final nm = itemName(item);
    if (r.chance(plan.p)) {
      s.broken.remove(item);
      (s.flags['temp'] as List?)?.remove(item);
      say(T('${nm.tr} yeniden çalışıyor.', '${nm.en} works again.'));
      if (plan.kemal) sanity('kemal', 10);
    } else {
      say(T('${nm.tr} tamir edilemedi.', 'Couldn\'t fix the ${nm.en.toLowerCase()}.'));
      if (plan.kemal) sanity('kemal', -10);
    }
    _log(_out);
    return List.of(_out);
  }

  // ------------------------------------------------------------ keşif
  T? cannotSend(String id) {
    final c = s.here(id);
    if (c == null) return const T('Burada değil.', 'Not here.');
    if (c.id == 'emir') return const T('Emir dışarı çıkamaz.', 'Emir can\'t go out.');
    if (c.id == 'can' && s.day < 8) return const T('Can 8. günden önce dışarı çıkamaz.', 'Jan can\'t go out before day 8.');
    if (c.level >= 2) return const T('Bu hâlde dışarı çıkamaz.', 'Too unwell to go out.');
    // Maskesiz de çıkılabilir; hastalanma riski yüksektir (bkz. [masked], _returnFrom).
    return null;
  }

  /// Keşfe gaz maskesi ve filtreyle çıkılabiliyor mu? Değilse maskesiz çıkılır.
  bool get masked => s.has('gas_mask') && s.n('mask_filter') > 0;

  /// Maskesiz keşifte ek risk: enfekte sonucu +[noMaskInfected] puan,
  /// diğer dönüşlerde de [noMaskSick] ihtimalle hastalanma (toplam yaklaşık yarı yarıya).
  static const noMaskInfected = 20;
  static const noMaskSick = 0.3;

  List<T> sendExpedition(String id, String loc, {int bonus = 10}) {
    _out.clear();
    final why = cannotSend(id);
    if (why != null) return [why];
    startTrip(id, loc, bonus: bonus);
    _log(_out);
    return List.of(_out);
  }

  /// Olaylar içinden de çağrılır: mesajları mevcut akışa ekler.
  bool startTrip(String id, String loc, {int bonus = 10}) {
    if (cannotSend(id) != null) return false;
    final c = s.chars[id]!;
    final mask = masked;
    if (mask) {
      s.take('mask_filter');
      s.take('gas_mask');
    }
    final hazmat = s.take('hazmat_suit');
    var dur = r.range(1, 3);
    if (id == 'defne') dur = (dur - 1).clamp(1, 3);
    c.away = true;
    s.expeditions.add({'char': id, 'loc': loc, 'back': s.day + dur, 'hazmat': hazmat, 'bonus': bonus, 'start': s.day, 'nomask': !mask});
    final l = locationOf(loc);
    say(mask
        ? T('${nameOf(id).tr} maskeyi taktı ve ${l.name.tr} için kapaktan çıktı.', '${nameOf(id).en} put on the mask and climbed out, heading for the ${l.name.en.toLowerCase()}.')
        : T('${nameOf(id).tr} maskesizdi. Ağzına ıslak bir bez bağladı ve ${l.name.tr} için kapaktan çıktı.', '${nameOf(id).en} had no mask. A wet cloth over the mouth, out through the hatch towards the ${l.name.en.toLowerCase()}.'));
    if (s.has('walkie')) say(T('Telsiz: Gün ${s.day + dur} dönüş.', 'Walkie: back on day ${s.day + dur}.'));
    return true;
  }

  void _returnFrom(Map<String, dynamic> e) {
    final c = s.chars[e['char']]!;
    final l = locationOf(e['loc'] as String);
    final nm = nameOf(c.id);
    final act = actOf(s.day);
    var loot = 50, inj = 20, inf = 10 + l.infected + tripRisk[act], miss = 5 + l.missing + tripRisk[act] ~/ 2;
    if (e['hazmat'] == true) inf -= 5;
    final noMask = e['nomask'] == true;
    if (noMask) inf += noMaskInfected;
    if (s.has('walkie')) miss -= 2;
    if (s.n('map') > 0) loot += 10;
    if (c.id == 'defne') loot += 10;
    if (l.id == 'hospital' && c.id == 'selin') { inf -= 5; loot += 10; c.addSanity(-10); }
    if (c.band == 'breaking' || c.band == 'crisis') miss *= 2;
    inf = inf.clamp(0, 100); miss = miss.clamp(0, 100);
    var empty = 15 + l.empty - (loot - 50) - (inf - 10) - (miss - 5);
    if (empty < 0) { loot += empty; empty = 0; }
    final x = r.next() * 100;
    String outcome;
    if (x < loot) { outcome = 'loot'; }
    else if (x < loot + inj) { outcome = 'hurt'; }
    else if (x < loot + inj + empty) { outcome = 'empty'; }
    else if (x < loot + inj + empty + inf) { outcome = 'infected'; }
    else { outcome = 'missing'; }

    s.expeditions.remove(e);
    if (outcome == 'missing') {
      say(T('${nm.tr} dönmedi. Kapağın altında bütün gece beklediler.', '${nm.en} didn\'t come back. They waited under the hatch all night.'));
      pend(s.day + 3, 'missing_return', {'char': c.id});
      return;
    }
    c.away = false;
    if (!noMask) s.add('gas_mask', 1);
    if (e['hazmat'] == true) s.add('hazmat_suit', 1);
    c.addSanity(e['bonus'] as int);
    say(T('${nm.tr} ${l.name.tr} keşfinden döndü.', '${nm.en} came back from the ${l.name.en.toLowerCase()}.'));
    if (outcome == 'loot' || outcome == 'hurt') {
      final cnt = l.maxItems == 2 ? 2 : r.range(l.maxItems >= 4 ? 3 : 2, l.maxItems);
      for (var i = 0; i < cnt; i++) {
        var it = r.pick(l.pool);
        if (l.id == 'hardware' && c.id == 'kemal' && r.chance(0.3)) it = 'radio_parts';
        gain(it, it == 'canned' ? 3 : it == 'water' ? 3 : unitOf(it));
      }
      if (outcome == 'hurt') sicken(c, ail: 'injured');
    } else if (outcome == 'empty') {
      say(const T('Eli boştu. Her şey çoktan alınmıştı.', 'Empty-handed. Everything was already gone.'));
    }
    if (noMask && outcome != 'infected' && c.level < 2 && r.chance(noMaskSick)) {
      sicken(c);
      say(T('Gri sis ${nm.tr} üzerinde iz bıraktı: ateşi çıktı.', 'The grey fog left its mark on ${nm.en}: a fever came on.'));
    }
    if (outcome == 'infected') {
      sicken(c);
      say(T('${nm.tr} kapaktan inerken öksürüyordu.', '${nm.en} was coughing on the way down the ladder.'));
      force('E12', {'char': c.id});
    }
  }

  // ------------------------------------------------------------ gece
  void endDay() {
    _out.clear();
    final d = s.day;
    s.flags.remove('offer'); // cevaplanmayan takas teklifi geçer
    for (final t in (s.flags['dayLog'] as List)) {
      _out.add(T.fromJson(t as Map));
    }
    (s.flags['dayLog'] as List).clear();
    if (_out.isNotEmpty) say(const T('—', '—'));

    // 1) yemek ve su sayaçları (keşifte olanlar dışarıda idare eder)
    for (final c in s.present) {
      c.hunger = c.fedToday ? 0 : c.hunger + 1;
      c.thirst = c.wateredToday ? 0 : c.thirst + 1;
      final hT = c.id == 'selin' ? 3 : 4; // Selin payını verir: açlığı bir gün erken
      if (c.hunger == hT || (c.hunger > hT && (c.hunger - hT) % 3 == 0)) {
        _drop(c, T('${nameOf(c.id).tr} açlıktan halsiz.', '${nameOf(c.id).en} is weak with hunger.'));
      }
      if (c.thirst == 3 || (c.thirst > 3 && (c.thirst - 3) % 3 == 0)) {
        _drop(c, T('${nameOf(c.id).tr} susuzluktan bitkin.', '${nameOf(c.id).en} is parched.'));
      }
    }

    // 2) akıl sağlığı
    _light(d);
    sanityAll(-dailySanity[actOf(d)] - (hard ? 2 : 0));
    for (final c in s.present) {
      if (c.hunger >= 2) c.addSanity(-5);
      if (c.quarantineUntil >= d) c.addSanity(-10);
    }
    if (!s.has('bucket') || (s.flags['noToiletUntil'] as int? ?? -1) >= d) {
      sanityAll(-10);
      say(const T('Tuvalet meselesi herkesi zorladı.', 'The toilet situation tested everyone.'));
    }
    if ((s.flags['ventBadUntil'] as int? ?? -1) >= d) sanityAll(-5);
    final can = s.here('can');
    if (can != null && can.level < 2 && !can.crisis && can.noTalkUntil < d) sanityAll(janCheer[actOf(d)], except: 'can');
    if (can != null && s.flags['cat'] == true) can.addSanity(5);
    final defne = s.here('defne');
    if (defne != null) {
      if (s.has('diary')) defne.addSanity(3);
      if (d - (defne.moraleLast['any'] ?? 0) >= 2) {
        defne.addSanity(-10);
        say(const T('Defne sıkıntıdan duvardaki çatlakları saydı. Yine.', 'Defne counted the cracks in the wall out of boredom. Again.'));
      }
    }

    // 3) hastalık ve iyileşme
    for (final c in s.present.toList()) {
      _health(c, d);
    }
    _spread(d);

    // 4) kriz davranışları
    for (final c in s.present.toList()) {
      if (c.crisis) {
        c.crisisDays++;
        if (c.crisisDays >= 3) {
          _crisisLong(c);
        } else if (r.chance(0.5)) {
          _crisisAct(c);
        }
      } else {
        c.crisisDays = 0;
      }
    }

    // 5) dedenin zulası (Can sayesinde)
    _zula(d);

    // 6) eşya aşınması (%3, geçici sökülenler geri gelir)
    final temp = List<String>.from(s.flags['temp'] as List? ?? const []);
    for (final it in temp) {
      if (r.chance(0.8)) s.broken.remove(it);
    }
    s.flags['temp'] = [];
    for (final it in wearable) {
      if (s.has(it) && r.chance(0.03)) {
        s.broken.add(it);
        say(T('${itemName(it).tr} bozuldu.', 'The ${itemName(it).en.toLowerCase()} broke.'));
      }
    }

    // 7) gecikmeli sonuçlar ve dönüşler
    _pending(d);
    for (final e in s.expeditions.where((e) => (e['back'] as int) <= d + 1).toList()) {
      _returnFrom(e);
    }
    if (s.flags['guitarNight'] == d && r.chance(0.15)) force('E02');

    // 8) sonlar
    _checkEnding(d);
    // 2. gece bölüm sonu (paywall öncesi uçurum, Gün 3'teki Emir'e bağlanır): gecenin son satırı
    if (d == 2 && s.ending == null) {
      say(const T('—', '—'));
      say(const T('Gece yarısı kapağın üstünde küçük, hafif ayak sesleri. Biri durdu, uzun uzun dinledi. Sonra uzaklaştı.', 'At midnight, small light footsteps above the hatch. Someone stopped and listened for a long time. Then moved away.'));
    }
    // 3. gece uçurumu: Gün 4'teki Can'ın ateşine bağlanır
    if (d == 3 && s.ending == null && s.here('can') != null) {
      say(const T('—', '—'));
      say(const T('Gece yarısı Can uyandı. Alnı ateş gibiydi.', 'At midnight Jan woke up. His forehead was burning.'));
    }
    s.night = List.of(_out);
    s.phase = 'night';
  }

  void nextDay() {
    if (s.ending != null) {
      s.phase = 'ended';
      return;
    }
    s.day++;
    _startDay();
  }

  void _drop(Char c, T why) {
    say(why);
    if (c.level == 0) {
      c.level = 1;
    } else {
      c.worsen('sick');
    }
    c.goodNights = 0;
    if (c.level >= 4) _death(c);
  }

  void _light(int d) {
    if (s.flags['lamp'] == true || s.flags['lightTonight'] == d) return;
    if (s.take('candles')) {
      sanityAll(3);
      return;
    }
    if (s.has('flashlight') && s.take('batteries')) return;
    sanityAll(-5);
    sanity('can', -5);
    say(const T('Işık yoktu. Gece çok uzun sürdü.', 'No light. The night went on forever.'));
  }

  /// Zorluk eğrisi (perdelere göre; story.dart actOf). İndeks 0 kullanılmaz.
  static const dailySanity = [0, 3, 5, 7, 9];
  /// Jan'ın her gece aileye verdiği moral; günler geçtikçe onun şakaları da tükenir.
  static const janCheer = [0, 5, 4, 3, 2];
  static const sickScale = [1.0, 0.8, 2.0, 3.5, 4.5];
  static const tripRisk = [0, 0, 4, 8, 12];

  double _sickP(Char c, int d) {
    var p = 0.02 * sickScale[actOf(d)];
    if (hard) p *= 1.3;
    if (c.id == 'can') p *= 1.5;
    if (c.id == 'can' && s.flags['canFragile'] == true) p *= 2;
    if (c.hunger >= 3 || c.thirst >= 2) p *= 2;
    if (s.n('blanket') > 0) p *= 0.9;
    if (s.flags['insulation'] == true) p *= 0.9;
    if ((s.flags['hygieneUntil'] as int? ?? -1) >= d) p *= 0.9;
    if (c.vitaminsUntil >= d) p *= 0.5;
    if ((s.flags['ventBadUntil'] as int? ?? -1) >= d) p *= 1.1;
    return p;
  }

  void _health(Char c, int d) {
    final well = c.hunger <= 1 && c.thirst <= 1;
    if (c.level < 2 && r.chance(_sickP(c, d))) {
      sicken(c);
      return;
    }
    switch (c.level) {
      case 1:
        c.goodNights = well ? c.goodNights + 1 : 0;
        if (c.goodNights >= 2) { c.level = 0; c.goodNights = 0; }
      case 2:
        c.sickNights++;
        if (c.ailment == 'injured') {
          if (well && c.sickNights >= 4) { c.level = 1; c.ailment = null; c.sickNights = 0; say(T('${nameOf(c.id).tr}\'in yarası kapandı.', '${nameOf(c.id).en}\'s wound has closed.')); }
          else if (!well && r.chance(0.1)) { _toCritical(c); }
        } else {
          if (well && r.chance(0.15)) { c.level = 1; c.ailment = null; c.sickNights = 0; say(T('${nameOf(c.id).tr}\'in ateşi düştü.', '${nameOf(c.id).en}\'s fever broke.')); }
          else if (r.chance(well ? 0.05 : 0.2)) { _toCritical(c); }
        }
      case 3:
        c.critNights++;
        if (c.critNights >= 4) _death(c);
    }
  }

  void _toCritical(Char c) {
    c.level = 3;
    c.critNights = 0;
    say(T('${nameOf(c.id).tr}\'in durumu ağırlaştı. Kritik.', '${nameOf(c.id).en} took a turn for the worse. Critical.'));
  }

  void _death(Char c) {
    c.level = 4;
    say(goneLine(c.id));
    for (final o in s.alive) {
      o.addSanity(-30);
    }
    // Ölüm oyunu bitirmez; kalanlar devam eder.
    final left = s.alive.length;
    if (left == 1) {
      say(const T('Sığınakta artık tek kişi kaldı.', 'Only one person is left in the bunker.'));
    } else if (left > 1) {
      say(T('Sığınakta artık $left kişi var.', '$left people are left in the bunker.'));
    }
  }

  void _spread(int d) {
    if ((s.flags['spreadUntil'] as int? ?? -1) < d) return;
    final p = s.has('disinfectant') ? 0.1 : 0.2;
    final healthy = s.present.where((c) => c.level < 2).toList();
    if (healthy.isNotEmpty && r.chance(p)) sicken(r.pick(healthy));
  }

  void _crisisAct(Char c) {
    switch (c.id) {
      case 'kemal':
        final pool = s.inv.keys.where((x) => wearable.contains(x) && !s.broken.contains(x)).toList();
        if (pool.isEmpty) break;
        final it = r.pick(pool);
        s.broken.add(it);
        if (!r.chance(0.2)) (s.flags['temp'] ??= []).add(it);
        say(T('Kemal gece yarısı ${itemName(it).tr.toLowerCase()} söktü. Sonra havalandırma borusuyla uzun uzun konuştu.', 'At midnight Kemal took apart the ${itemName(it).en.toLowerCase()}. Then he had a long chat with the vent pipe.'));
      case 'selin':
        if (s.take('canned')) say(const T('Selin kendi payını ve bir konserveyi kapağın önüne bıraktı. "Dışarıda aç biri vardır."', 'Selin left her share and a can by the hatch. "Someone out there is hungry."'));
        if (r.chance(0.3)) {
          say(const T('Kapağı açık bırakmış. Sabah bir şeyler eksikti.', 'She left the hatch unlatched. Something was missing by morning.'));
          loseRandom(1);
        }
      case 'defne':
        if (s.has('gas_mask') && s.n('mask_filter') > 0) {
          say(const T('Defne gece gizlice maskeyi alıp çıktı.', 'Defne slipped out at night with the mask.'));
          startTrip('defne', 'houses');
        } else {
          say(const T('Defne maskesiz, birkaç dakikalığına kapağı araladı. "Sadece hava."', 'Defne cracked the hatch without a mask, just for a few minutes. "Just air."'));
          if (r.chance(0.2)) sicken(c);
        }
      case 'can':
        c.noTalkUntil = s.day + 1;
        say(const T('Can bütün gün yalnızca Havuç\'la konuştu.', 'Jan spoke only to Carrot all day.'));
    }
  }

  void _crisisLong(Char c) {
    switch (c.id) {
      case 'kemal':
        if (s.flags['ventPulled'] != s.day - 1) {
          say(const T('Kemal havalandırmayı söktü. "Bunu daha iyi yapabilirim." Yapamadı.', 'Kemal pulled the vent apart. "I can do better than this." He couldn\'t.'));
          s.flags['ventPulled'] = s.day;
          force('E04');
        }
      case 'selin':
        say(const T('Selin kapağı açtı ve dışarıdaki birine "Gel," dedi.', 'Selin opened the hatch and said "Come in" to someone outside.'));
        force('E32');
      case 'defne':
        c.gone = true;
        s.ending = 'separation';
        say(const T('Sabah Defne\'nin ranzası boştu. Günlüğün son sayfası yırtılmıştı.', 'In the morning Defne\'s bunk was empty. The last page of the diary was torn out.'));
      case 'can':
        s.flags['canFragile'] = true;
        say(const T('Can yemekten de oyundan da vazgeçti. Yalnızca Havuç\'a sarılıyor.', 'Jan has given up on food and games. He just holds Carrot.'));
    }
  }

  void _zula(int d) {
    final can = s.here('can');
    final i = s.flags['zula'] as int;
    if (can == null || i >= 5) return;
    if (!r.chance(s.flags['zulaBoost'] == d ? 0.5 : 0.15)) return;
    s.flags['zula'] = i + 1;
    say(zulaLines[i]);
    switch (i) {
      case 0: gain('canned', 2);
      case 1: gain('map', 1);
      case 2: gain('flare', 1);
      case 3: gain('ammo_box', 1);
      case 4: gain('grandpa_diary', 1); s.flags['rescue'] = (s.flags['rescue'] as int) + 1;
    }
  }

  void _pending(int d) {
    for (final p in s.pending.where((p) => (p['day'] as int) <= d).toList()) {
      s.pending.remove(p);
      switch (p['kind']) {
        case 'stranger_gift':
          say(const T('Kapağın önünde üç konserve vardı. Yabancı sözünü tutmuştu.', 'Three cans were left by the hatch. The stranger kept his word.'));
          gain('canned', 3);
        case 'break_in':
          if (s.has('padlock') || s.n('rifle') > 0 || s.flags['dog'] == true || (s.flags['watchUntil'] as int? ?? -1) >= d) {
            say(const T('Gece biri kapağı zorladı. Kilit ve tüfeğin gölgesi onu geri gönderdi.', 'Someone forced the hatch at night. The lock and the shadow of a rifle sent him away.'));
          } else {
            say(const T('Gece biri kapağı zorladı ve içeri uzandı. Sabah eksikler sayıldı.', 'Someone forced the hatch at night and reached in. In the morning they counted what was missing.'));
            loseRandom(2);
          }
        case 'missing_return':
          final c = s.chars[p['char']]!;
          if (r.chance(0.3)) {
            c.away = false;
            c.level = c.level < 1 ? 1 : c.level;
            s.add('gas_mask', 1);
            say(T('Üç gün sonra kapak çalındı. ${nameOf(c.id).tr}! Zayıf, sessiz ama hayatta.', 'Three days later, a knock. ${nameOf(c.id).en}! Thin, quiet, but alive.'));
            for (final o in s.present) { o.addSanity(15); }
          } else {
            c.gone = true;
            c.away = false;
            say(T('${nameOf(c.id).tr} için beklemeyi bıraktılar. Kimse bunu yüksek sesle söylemedi.', 'They stopped waiting for ${nameOf(c.id).en}. Nobody said it out loud.'));
            for (final o in s.alive) { o.addSanity(-30); }
          }
        case 'havuc_back':
          say(const T('Havuç, ranzanın arkasından çıktı. Can onu bir saat bırakmadı.', 'Carrot turned up behind the bunk. Jan didn\'t let go of him for an hour.'));
          s.add('havuc', 1);
          sanity('can', 15);
        case 'chain':
          force(p['event'] as String, Map<String, dynamic>.from(p)..remove('day')..remove('kind')..remove('event'));
        case 'gift_item':
          gain(p['item'] as String, unitOf(p['item'] as String));
      }
    }
  }

  /// Sığınağa girenler (Emir katıldıysa o da). Babasıyla giden Emir kayıp sayılmaz.
  List<Char> get members => s.chars.values.where((c) => !(c.id == 'emir' && s.flags['emirLeft'] == true)).toList();

  /// Ölenler, kaybolanlar ve ayrılanlar.
  List<Char> get lost => members.where((c) => !c.alive).toList();

  /// Konvoy sonu: herkes hayattaysa Kurtarılış, kayıp varsa Geç Gelen Işık.
  String rescueEnding() => lost.isEmpty ? 'rescued' : 'rescued_losses';

  /// Son gün (20) sonu, hayatta kalan sayısına göre.
  String _fortyEnding() {
    final alive = s.alive.toList();
    if (alive.isEmpty) return 'silence';
    if (alive.length == 1) return 'last_one';
    final l = lost.length;
    if (l == 0) return alive.any((c) => c.crisis) ? 'all_scarred' : 'our_way';
    if (l == 1) return 'our_way_losses';
    return 'few';
  }

  void _checkEnding(int d) {
    if (s.ending != null) return;
    final alive = s.alive.toList();
    final waiting = s.pending.any((p) => p['kind'] == 'missing_return');
    // Tek kişi kalınca oyun bitmez; son, son günde hayatta kalan sayısına göre belirlenir.
    if (alive.isEmpty && !waiting) {
      s.ending = 'silence';
    } else if (s.present.where((c) => c.crisis).length >= 2) {
      s.ending = 'crisis';
    } else if (d >= lastDay) {
      s.ending = _fortyEnding();
    }
  }
}

T healthName(Char c) => switch (c.level) {
      0 => const T('Sağlıklı', 'Healthy'),
      1 => const T('Yorgun', 'Tired'),
      2 => c.ailment == 'injured' ? const T('Yaralı', 'Injured') : const T('Hasta', 'Sick'),
      3 => const T('Kritik', 'Critical'),
      _ => const T('Artık yok', 'Gone'),
    };
