// Akşam takas teklifleri: günün olayından sonra kapıya bir ziyaretçi gelir ve tek bir takas önerir.
// Teklif ailenin elinde fazla olandan ister, eksik olanı verir. Kabul / Pazarlık / Reddet.
// Hurdacı (E14) günlerinde gelmez. Gün bitince teklif geçer.
import 'engine.dart';
import 'story.dart';

/// Bir günün akşamında ziyaretçi gelme ihtimali; birinin akıl sağlığı 35'in altındaysa daha sık.
const offerChance = 0.5;
const offerChanceLowMorale = 0.65;

class Visitor {
  final String id;
  final T name, intro, yes, no, angry;
  final double generosity;
  const Visitor(this.id, this.name, this.intro, this.yes, this.no, this.angry, this.generosity);
}

const visitors = <Visitor>[
  Visitor('tayfun', T('Hurdacının çırağı Tayfun', 'Tayfun, the junkman\'s apprentice'),
      T('Kapakta hızlı, kısa vuruşlar. "Ustam bilmesin," diye fısıldıyor bir delikanlı. "Kendi hesabıma çalışıyorum."', 'Quick, short knocks. "Don\'t tell my boss," a young man whispers. "I\'m working for myself now."'),
      T('"Ustama selam söylemeyin." Tayfun koşarak uzaklaştı.', '"Don\'t say hi to my boss." Tayfun ran off.'),
      T('"Ustam haklıymış, siz zor müşterisiniz."', '"My boss was right, you\'re tough customers."'),
      T('"Pazarlık mı? Ustamdan öğrenmişsiniz." Tayfun kapağı kendisi kapattı.', '"Haggling? You learned that from my boss." Tayfun shut the hatch himself.'),
      1.1),
  Visitor('saime', T('Üst sokaktan Saime teyze', 'Mrs Saime from up the street'),
      T('Çantalı, maskeli, yaşlı bir kadın. "Evladım, bende fazlası var, sizde başka fazlası vardır."', 'An old woman with a shopping bag and a mask. "Dear, I have extra of this, you surely have extra of something else."'),
      T('"Allah bereket versin." Saime teyze çantasını sıkıca kapadı.', '"Bless you." Mrs Saime snapped her bag shut.'),
      T('"Peki evladım, başka kapılar da var."', '"All right, dear, there are other doors."'),
      T('"Benimle pazarlık mı? Bu yaşta?" Saime teyze darıldı ve gitti.', '"Haggling with me? At my age?" Mrs Saime took offence and left.'),
      1.25),
  Visitor('riza', T('Yaşlı balıkçı Rıza', 'Rıza, the old fisherman'),
      T('Lastik çizmeli, sakallı bir adam. "Deniz kapandı, ben de kapı kapı dolaşıyorum. Takas?"', 'A bearded man in rubber boots. "The sea\'s closed, so I go door to door. Trade?"'),
      T('"Rast gele." Rıza çizmelerini sürüyerek uzaklaştı.', '"Fair winds." Rıza shuffled off in his boots.'),
      T('"Balık da her oltaya gelmez." Rıza omuz silkti.', '"Not every fish takes the hook." Rıza shrugged.'),
      T('"Ben otuz yıl balık pazarında pazarlık ettim." Rıza güldü ve gitti.', '"I haggled at the fish market for thirty years." Rıza laughed and left.'),
      1.0),
  Visitor('twins', T('Kardeşler Ozan ve Ece', 'Siblings Ozan and Ece'),
      T('İki genç, aynı battaniyenin altında. "Ailemiz için toplıyoruz. Adil olsun, söz."', 'Two teenagers under one blanket. "We\'re gathering for our family. Fair deal, promise."'),
      T('Ece el salladı. Ozan saydı. İkisi de memnundu.', 'Ece waved. Ozan counted. Both seemed happy.'),
      T('"Tamam. Başka zaman." Ece kardeşini çekiştirdi.', '"Okay. Another time." Ece tugged her brother away.'),
      T('Ozan "Fazla bile verdik," dedi. Ece onu sürükleyerek götürdü.', 'Ozan said, "That was already too much." Ece dragged him away.'),
      0.9),
  Visitor('medic', T('Gönüllü sağlık görevlisi', 'A volunteer medic'),
      T('Turuncu yelekli, yorgun bir kadın. "Ekipten ayrı düştüm. Elimde biraz malzeme var; karşılığında bir şey lazım."', 'A tired woman in an orange vest. "I lost my team. I have some supplies; I need something in return."'),
      T('"Kendinize iyi bakın." Görevli bir sonraki kapıya yürüdü. Selin arkasından baktı.', '"Take care of yourselves." The medic moved on to the next door. Selin watched her go.'),
      T('"Anlıyorum. Herkesin derdi var."', '"I understand. Everyone has troubles."'),
      T('"Ben burada pazar kurmadım." Görevli başını salladı ve gitti.', '"I\'m not running a market here." The medic shook her head and left.'),
      1.05),
  Visitor('courier', T('Bisikletli kurye', 'A courier on a bicycle'),
      T('Zincir sesi, fren sesi. "Kargo yok artık ama ticaret var!" diyor maskeli bir kurye.', 'A chain rattle, a squeal of brakes. "No more parcels, but there\'s trade!" says a masked courier.'),
      T('"Teslim edildi!" Kurye pedallara bastı.', '"Delivered!" The courier pushed off.'),
      T('"İade kabul edildi." Kurye güldü ve gitti.', '"Return accepted." The courier laughed and left.'),
      T('"Bu fiyata bu bölgeye gelinmez." Kurye bir daha durmadı.', '"Nobody delivers here for that price." The courier didn\'t stop again.'),
      1.0),
];

/// Değer tablosu (oyuncunun gördüğü 1 parça için: 1 konserve, 1 pil = 3 gece, 1 filtre = 3 keşif ...).
const _value = <String, int>{
  'canned': 3, 'water': 3, 'batteries': 4, 'candles': 2, 'matches': 3, 'lighter': 3, 'mask_filter': 5, 'gas_mask': 14,
  'first_aid_kit': 8, 'fever_pills': 4, 'vitamins': 4, 'disinfectant': 4, 'hygiene_kit': 3, 'playing_cards': 3,
  'magazine': 2, 'storybook': 3, 'chess_set': 4, 'guitar': 4, 'photo_album': 4, 'rope': 2, 'duct_tape': 3, 'padlock': 3,
  'ammo_box': 5, 'radio_parts': 5, 'cat_food': 2, 'pasta': 4, 'blanket': 3, 'walkie': 5, 'map': 4, 'hazmat_suit': 6,
  'axe': 3, 'rat_trap': 2, 'camp_stove': 5, 'rifle': 6,
};

/// Ailenin vermeyeceği eşyalar.
const _keep = {'havuc', 'diary', 'bucket', 'toolbox', 'gas_mask', 'radio', 'flashlight', 'empty_can', 'radio_parts'};

int pieces(GameState s, String id) {
  final u = unitOf(id);
  return u > 1 ? s.n(id) ~/ u : s.n(id);
}

extension Offers on Game {
  Map<String, dynamic>? get offer => s.flags['offer'] == null ? null : Map<String, dynamic>.from(s.flags['offer'] as Map);
  Visitor visitorOf(String id) => visitors.firstWhere((v) => v.id == id);

  /// Sabah, günün olayı seçildikten sonra çağrılır.
  void rollOffer() {
    s.flags.remove('offer');
    final low = s.present.any((c) => c.sanity < 35);
    if (s.day < 2 || s.day >= Game.lastDay || visitorDays.contains(s.day) || !r.chance(low ? offerChanceLowMorale : offerChance)) return;
    final o = _makeOffer();
    if (o != null) s.flags['offer'] = o;
  }

  Map<String, dynamic>? _makeOffer() {
    // Verilecek: elde fazla olan (yiyecek/su en az 5 parça varsa)
    final giveable = <String>[
      for (final id in s.inv.keys)
        if (_value.containsKey(id) && !_keep.contains(id) && !s.broken.contains(id) && pieces(s, id) >= ((id == 'canned' || id == 'water') ? 5 : 1)) id,
    ];
    if (giveable.isEmpty) return null;
    // Alınacak: önce genel taban ağırlıklar, sonra eksikler üstüne yazılır (eksik olan öne çıkar).
    final sanities = s.present.map((c) => c.sanity).toList();
    final avgSanity = sanities.isEmpty ? 100 : sanities.reduce((a, b) => a + b) / sanities.length;
    final lowest = sanities.isEmpty ? 100 : sanities.reduce((a, b) => a < b ? a : b);
    final sick = s.present.any((c) => c.level >= 2);
    // Moral düştükçe moral eşyası teklifleri sıklaşır.
    final moraleW = lowest < 30 ? 7 : avgSanity < 60 ? 4 : 1;
    final needs = <String, int>{
      'canned': 2, 'water': 2, 'batteries': 1, 'mask_filter': 1, 'vitamins': 1, 'disinfectant': 1, 'duct_tape': 1, 'matches': 1, 'candles': 1,
      'playing_cards': moraleW, 'storybook': moraleW, 'magazine': moraleW, 'guitar': (moraleW / 2).ceil(),
      if (!s.has('chess_set')) 'chess_set': moraleW,
      if (lowest < 30) 'photo_album': 4,
    };
    if (pieces(s, 'canned') <= 4) needs['canned'] = 6;
    if (pieces(s, 'water') <= 4) needs['water'] = 6;
    if (!s.has('gas_mask')) needs['gas_mask'] = 4;
    if (s.has('gas_mask') && pieces(s, 'mask_filter') == 0) needs['mask_filter'] = 4;
    if (sick && pieces(s, 'first_aid_kit') == 0) needs['first_aid_kit'] = 3;
    if (sick) needs['fever_pills'] = 3;
    if (s.has('flashlight') && pieces(s, 'batteries') == 0) needs['batteries'] = 3;
    if (s.n('candles') == 0 && s.flags['lamp'] != true) needs['candles'] = 3;
    final v = r.pick(visitors);
    for (var tries = 0; tries < 8; tries++) {
      final get = _weighted(needs);
      final opts = giveable.where((g) => g != get).toList();
      if (opts.isEmpty) continue;
      final give = r.pick(opts);
      final have = pieces(s, give);
      final maxGive = (give == 'canned' || give == 'water') ? (have - 3).clamp(1, 3) : have.clamp(1, 2);
      final giveQ = r.range(1, maxGive);
      // Perde ilerledikçe takaslar pahalanır (1.1 → 0.85).
      const actPrice = [1.0, 1.1, 1.0, 0.92, 0.85];
      final worth = _value[give]! * giveQ * v.generosity * actPrice[actOf(s.day)] * (0.85 + r.next() * 0.3);
      final getQ = (worth / _value[get]!).round();
      if (getQ < 1 || getQ > 6) continue;
      return {'v': v.id, 'give': give, 'giveQ': giveQ, 'get': get, 'getQ': getQ, 'haggled': false};
    }
    return null;
  }

  String _weighted(Map<String, int> w) {
    final total = w.values.fold<int>(0, (a, b) => a + b);
    var x = r.next() * total;
    for (final e in w.entries) {
      x -= e.value;
      if (x < 0) return e.key;
    }
    return w.keys.last;
  }

  bool get canAffordOffer {
    final o = offer;
    return o != null && pieces(s, o['give'] as String) >= (o['giveQ'] as int);
  }

  /// how: 'accept' | 'haggle' | 'decline'
  List<T> resolveOffer(String how) {
    final o = offer;
    if (o == null) return const [];
    final v = visitorOf(o['v'] as String);
    final out = <T>[];
    void accept() {
      final give = o['give'] as String, get = o['get'] as String;
      final gq = (o['giveQ'] as int) * unitOf(give), rq = (o['getQ'] as int) * unitOf(get);
      s.add(give, -gq);
      s.add(get, rq);
      out.add(T('−${o['giveQ']} ${itemName(give).tr}', '−${o['giveQ']} ${itemName(give).en}'));
      out.add(T('+${o['getQ']} ${itemName(get).tr}', '+${o['getQ']} ${itemName(get).en}'));
      out.add(v.yes);
      s.flags.remove('offer');
    }

    switch (how) {
      case 'accept':
        if (!canAffordOffer) return const [T('Bu takas için elinizde yeterince yok.', 'You don\'t have enough for this trade.')];
        accept();
      case 'haggle':
        final x = r.next();
        if (x < 0.55) {
          o['getQ'] = (o['getQ'] as int) + 1;
          out.add(const T('"Peki, peki. Bir tane daha." Pazarlık işe yaradı.', '"Fine, fine. One more." The haggling worked.'));
          if (!canAffordOffer) {
            s.flags['offer'] = o..['haggled'] = true;
            return out;
          }
          accept();
        } else if (x < 0.8) {
          out.add(const T('"Son teklifim bu." Ziyaretçi kollarını kavuşturdu.', '"That\'s my final offer." The visitor folded their arms.'));
          s.flags['offer'] = o..['haggled'] = true;
        } else {
          out.add(v.angry);
          s.flags.remove('offer');
        }
      default:
        out.add(v.no);
        s.flags.remove('offer');
    }
    (s.flags['dayLog'] as List).addAll(out.map((t) => t.toJson()));
    return out;
  }
}
