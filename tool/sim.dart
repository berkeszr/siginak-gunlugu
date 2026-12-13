// Denge simülasyonu: basit bir bot binlerce oyun oynar. Çalıştır: dart run tool/sim.dart [oyun]
import 'dart:convert';
import '../lib/game/engine.dart';
import '../lib/game/events.dart';
import '../lib/game/texts.dart';
import '../lib/game/scavenge.dart';
import '../lib/game/offers.dart';

final stat = <String, int>{};
void main(List<String> args) {
  final n = args.isEmpty ? 2000 : int.parse(args.first);
  // 'smart': hikâyede yardımsever/akılcı seçenekleri (A) tercih eden bot, düşünerek oynayan oyuncuya yaklaşım.
  final smart = args.contains('smart');
  final hard = args.contains('hard');
  var reached = 0, fullRescue = 0, anyRescue = 0, wholeFamily = 0;
  final endCount = <String, int>{};
  final evCount = <String, int>{};
  var days = 0, rescueInfo = 0;
  for (var i = 0; i < n; i++) {
    var g = Game.newGame(i * 7919 + 13, hard: hard);
    final bot = Rng(i + 99);
    g.startScavenge();
    botScavenge(g);
    g.choosePack(bot.chance(0.5) ? 'A' : 'B');
    var guard = 0;
    while (g.s.phase != 'ended' && guard++ < 60) {
      // kayıt/yükleme her gün denenir
      g = Game(GameState.fromJson(jsonDecode(jsonEncode(g.s.toJson())) as Map));
      evCount[g.s.eventId!] = (evCount[g.s.eventId!] ?? 0) + 1;
      final side = g.s.flags['side'];
      if (side is String && side.startsWith('H')) stat['gizli_$side'] = (stat['gizli_$side'] ?? 0) + 1;
      final r = g.suggestRation();
      g.applyRation(r.food, r.water);
      final ok = g.options.where((o) => o.ok(g)).toList();
      if (ok.isEmpty) throw 'no option ${g.s.eventId} day ${g.day}';
      final storyDay = g.s.eventId!.startsWith('S');
      final a = ok.where((o) => o.key == 'A').firstOrNull;
      g.choose(smart && storyDay && a != null && (g.s.eventId != 'S18' && g.s.eventId != 'S19') ? a.key : bot.pick(ok).key);
      g.finishResult();
      if (g.s.phase == 'ended') break;
      botEvening(g, bot);
      g.endDay();
      for (final t in g.s.night) {
        for (final k in ['açlıktan', 'susuzluktan', 'hastalandı', 'yaralandı', 'Kritik', 'Işık yoktu', 'dönmedi', 'Tuvalet', 'bozuldu', 'sıkıntıdan', 'keşfinden döndü', 'Eli boştu']) {
          if (t.tr.contains(k)) stat[k] = (stat[k] ?? 0) + 1;
        }
        if (t.tr.contains('hırka') || t.tr.contains('Havuç, yastığın') || t.tr.contains('alet çantası açık') || t.tr.contains('yeni bir sayfa')) {
          stat['ölüm'] = (stat['ölüm'] ?? 0) + 1;
          stat['ölüm_günü'] = (stat['ölüm_günü'] ?? 0) + g.day;
        }
      }
      if (g.day == 10) { stat['g10_food'] = (stat['g10_food'] ?? 0) + g.s.n('canned'); stat['g10_water'] = (stat['g10_water'] ?? 0) + g.s.n('water'); stat['g10_n'] = (stat['g10_n'] ?? 0) + 1; }
      g.nextDay();
    }
    if (g.s.phase != 'ended') throw 'stuck';
    endCount[g.s.ending!] = (endCount[g.s.ending!] ?? 0) + 1;
    if (g.day >= Game.lastDay) reached++;
    if (g.day >= Game.lastDay && g.lost.isEmpty && g.s.ending != 'crisis') wholeFamily++;
    if (g.s.ending == 'rescued') fullRescue++;
    if (g.s.ending == 'rescued' || g.s.ending == 'rescued_losses') anyRescue++;
    days += g.day;
    rescueInfo += g.s.flags['rescue'] as int;
  }
  print('oyun: $n${smart ? ' (akıllı bot)' : ''}${hard ? ' (zor mod)' : ''}  ortalama gün: ${(days / n).toStringAsFixed(1)}  ort. kurtarma bilgisi: ${(rescueInfo / n).toStringAsFixed(2)}');
  String pc(int k) => '${(100 * k / n).toStringAsFixed(1)}%';
  print('  20. güne ulaşan: ${pc(reached)}  ·  kurtarılan (herhangi): ${pc(anyRescue)}  ·  ailece kurtarılan: ${pc(fullRescue)}  ·  20. gün tüm aile: ${pc(wholeFamily)}');
  final keys = endCount.keys.toList()..sort((a, b) => endCount[b]!.compareTo(endCount[a]!));
  for (final k in keys) {
    print('  ${endings[k]!.title.tr.padRight(16)} ${(100 * endCount[k]! / n).toStringAsFixed(1)}%');
  }
  final ev = evCount.keys.toList()..sort();
  print('olay sıklığı (oyun başına): ${ev.map((e) => '$e ${(evCount[e]! / n).toStringAsFixed(2)}').join(' · ')}');
  print('olay sayısı: ${events.length}');
  stat.forEach((k, v) => print('  $k: ${(v / n).toStringAsFixed(2)}'));
}

void botEvening(Game g, Rng bot) {
  final s = g.s;
  if (g.sideEvent != null) {
    final ok = g.sideOptions().where((o) => o.ok(g)).toList();
    if (ok.isNotEmpty) g.resolveSide(bot.pick(ok).key);
  }
  if (g.offer != null) g.resolveOffer(g.canAffordOffer ? 'accept' : 'decline');
  for (final c in s.present.toList()) {
    if (c.level >= 2) {
      if (g.cannotTreat(c.id, 'kit') == null) { g.treat(c.id, 'kit'); }
      else if (g.cannotTreat(c.id, 'pills') == null) { g.treat(c.id, 'pills'); }
      else if (g.cannotTreat(c.id, 'care') == null) { g.treat(c.id, 'care'); }
    }
  }
  for (final it in List.of(s.broken)) {
    if (g.cannotRepair(it) == null) g.repair(it);
  }
  for (final rc in Game.recipes.keys) {
    if (g.cannotCraft(rc) == null) g.craft(rc);
  }
  final low = s.present.where((c) => c.sanity < 50).length;
  if (low > 0) {
    for (final it in ['playing_cards', 'guitar', 'storybook']) {
      if (g.cannotUse(it) == null) { g.useItem(it, []); break; }
    }
  }
  if (g.cannotUse('chess_set') == null && s.here('kemal') != null && s.here('defne') != null) g.useItem('chess_set', ['kemal', 'defne']);
  final album = s.present.where((c) => c.sanity < 20).isNotEmpty;
  if (album && g.cannotUse('photo_album') == null) g.useItem('photo_album', []);
  final sickAny = s.present.any((c) => c.level >= 2);
  final loc = s.n('water') < s.n('canned') ? 'houses' : 'market';
  if (s.expeditions.isEmpty) {
    final why = ['defne', 'kemal', 'selin'].map((id) => g.cannotSend(id)?.tr ?? 'OK').toSet().join(' / ');
    stat['send: $why'] = (stat['send: $why'] ?? 0) + 1;
  }
  for (final id in ['defne', 'kemal', 'selin', 'can']) {
    if (g.cannotSend(id) == null && g.masked && s.chars[id]!.sanity > 25) {
      g.sendExpedition(id, sickAny && s.n('first_aid_kit') == 0 ? 'pharmacy' : (s.n('radio') == 0 && id == 'kemal' ? 'hardware' : loc));
      break;
    }
  }
}

const _val = {'canned': 14, 'water': 14, 'gas_mask': 30, 'mask_filter': 20, 'toolbox': 12, 'flashlight': 9, 'batteries': 8, 'first_aid_kit': 12, 'radio': 12, 'fever_pills': 5, 'candles': 5, 'camp_stove': 4, 'pasta': 4, 'chess_set': 7, 'photo_album': 6, 'playing_cards': 6, 'walkie': 4, 'padlock': 4, 'duct_tape': 4};

void botScavenge(Game g) {
  // Açgözlü bot: kollar dolana kadar bütün odalardaki en değerli eşyayı alır.
  while (!g.armsFull) {
    String? bestRoom; var bestIdx = -1; var bv = -1;
    for (final r in rooms) {
      for (final (i, e) in g.roomItems(r.id).indexed) {
        // Azalan getiri: aynı eşyadan ikincisi daha az değerli (gerçek oyuncu çeşit alır).
        final same = g.carried.where((c) => c['id'] == e['id']).length;
        final v = ((_val[e['id']] ?? 2) / (1 + same)).round();
        if (v > bv) { bv = v; bestRoom = r.id; bestIdx = i; }
      }
    }
    if (bestRoom == null) break;
    g.takeItem(bestRoom, bestIdx);
  }
  g.finishScavenge();
}
