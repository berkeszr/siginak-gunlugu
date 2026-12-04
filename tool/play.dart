// Sohbette demo oynatmak için komut satırı: dart run tool/play.dart <new seed|pack A|day '{json}'|adjust '{json}'|show>
import 'dart:convert';
import 'dart:io';
import '../lib/game/engine.dart';
import '../lib/game/texts.dart';
import '../lib/game/scavenge.dart';

const path = '/home/user/play.json';

void main(List<String> a) {
  final cmd = a.first;
  if (cmd == 'new') {
    final g = Game.newGame(int.parse(a[1]));
    File(path).writeAsStringSync(jsonEncode(g.s.toJson()));
    print('YENİ OYUN (intro). Paket seç: A Haber (radyo+4 konserve+iskambil) / B Bakım (ilk yardım+4 su+dergi)');
    return;
  }
  final g = Game(GameState.fromJson(jsonDecode(File(path).readAsStringSync()) as Map));
  if (cmd == 'pack') g.choosePack(a[1]);
  if (cmd == 'start') g.startScavenge();
  if (cmd == 'take') { final idx = (a.length > 2 ? a[2].split(',').map(int.parse).toList() : <int>[])..sort(); for (final i in idx.reversed) { print(g.takeItem(a[1], i) ? 'AL: $i' : 'ALINAMADI: $i'); } }
  if (cmd == 'back') g.putBack(int.parse(a[1]));
  if (cmd == 'done' && g.s.phase == 'scavenge') g.finishScavenge();
  if (cmd == 'adjust') _adjust(g, jsonDecode(a[1]) as Map);
  if (cmd == 'day') {
    final j = jsonDecode(a[1]) as Map;
    if (g.s.phase == 'morning') {
      final sug = g.suggestRation();
      final food = j['food'] != null ? Set<String>.from(j['food'] as List) : sug.food;
      final water = j['water'] != null ? Set<String>.from(j['water'] as List) : sug.water;
      g.applyRation(food, water);
      print('PAYLAŞTIRMA yemek: ${food.join(",")} | su: ${water.join(",")}');
    }
    if (g.s.phase == 'event') {
      final opt = g.options.where((o) => o.key == j['choice']).firstOrNull;
      if (opt == null || !opt.ok(g)) {
        print('HATA: seçenek geçersiz/kilitli: ${j['choice']}');
      } else {
        g.choose(opt.key);
        print('SONUÇ (${opt.label.tr}):');
        for (final t in g.s.result) print('  ${t.tr}');
        g.finishResult();
      }
    }
    if (g.s.phase == 'evening') {
      for (final e in (j['evening'] as List? ?? const [])) {
        final m = e as Map;
        List<T> out = [];
        if (m['use'] != null) out = g.useItem(m['use'] as String, List<String>.from(m['users'] as List? ?? const []));
        if (m['send'] != null) out = g.sendExpedition((m['send'] as List)[0] as String, (m['send'] as List)[1] as String);
        if (m['treat'] != null) out = g.treat((m['treat'] as List)[0] as String, (m['treat'] as List)[1] as String);
        if (m['craft'] != null) out = g.craft(m['craft'] as String);
        if (m['repair'] != null) out = g.repair(m['repair'] as String);
        if (m['adjust'] != null) _adjust(g, m['adjust'] as Map);
        for (final t in out) print('AKŞAM: ${t.tr}');
      }
      if (j['end'] != false) {
        g.endDay();
        print('GECE ${g.day}:');
        for (final t in g.s.night) print('  ${t.tr}');
        g.nextDay();
      }
    }
  }
  File(path).writeAsStringSync(jsonEncode(g.s.toJson()));
  _show(g);
}

void _adjust(Game g, Map m) {
  (m['inv'] as Map? ?? {}).forEach((k, v) => g.s.add(k as String, v as int));
  (m['sanity'] as Map? ?? {}).forEach((k, v) => g.s.chars[k]?.addSanity(v as int));
  (m['level'] as Map? ?? {}).forEach((k, v) { final c = g.s.chars[k]; if (c != null) { c.level = (v as int).clamp(0, 4); if (c.level < 2) c.ailment = null; else c.ailment ??= 'sick'; } });
  (m['flags'] as Map? ?? {}).forEach((k, v) => g.s.flags[k as String] = v);
  print('DÜZENLEME uygulandı: ${jsonEncode(m)}');
}

void _show(Game g) {
  final s = g.s;
  print('---- DURUM: Gün ${s.day} · faz ${s.phase}');
  if (s.ending != null && (s.phase == 'ended' || s.phase == 'night')) {
    final e = endings[s.ending]!;
    print('SON: ${e.title.tr} — ${e.text.tr}');
    return;
  }
  for (final c in s.chars.values) {
    print('  ${nameOf(c.id).tr.padRight(6)} ${c.alive ? healthName(c).tr : 'YOK'}${c.away ? ' (dışarıda)' : ''} · akıl ${c.sanity} · açlık ${c.hunger} · susuzluk ${c.thirst}${c.crisisDays > 0 ? ' · kriz ${c.crisisDays}. gün' : ''}');
  }
  final inv = s.inv.entries.map((e) => '${itemName(e.key).tr} ${e.value}${s.broken.contains(e.key) ? "(bozuk)" : ""}').join(', ');
  print('  ENVANTER: $inv');
  final extra = [if (s.flags['lamp'] == true) 'teneke lamba', if (s.flags['insulation'] == true) 'yalıtım', if (s.flags['cat'] == true) 'kedi', if ((s.flags['meals'] as int? ?? 0) > 0) 'pişmiş makarna ${s.flags['meals']}', 'kurtarma bilgisi ${s.flags['rescue']}'];
  print('  EK: ${extra.join(", ")}');
  for (final e in s.expeditions) print('  KEŞİF: ${e['char']} → ${e['loc']} (dönüş ~Gün ${e['back']})');
  if (s.phase == 'scavenge') {
    print('TAŞINAN: ${g.carriedCount}/$carryLimit · ${carryLine(g.carriedCount).tr}');
    for (final (i, e) in g.carried.indexed) print('  ELDE $i: ${itemName(e['id'] as String).tr}×${e['qty']} (${e['room']})');
    for (final r in rooms) {
      final it = g.roomItems(r.id);
      print('  ODA ${r.id} (${r.name.tr}): ${[for (final (i, e) in it.indexed) '$i:${itemName(e['id'] as String).tr}×${e['qty']}'].join('  ')}');
    }
  }
  if (s.phase == 'morning') {
    print('SABAH:');
    for (final t in s.morning) print('  ${t.tr}');
    final r = g.suggestRation();
    print('ÖNERİ yemek: ${r.food.join(",")} | su: ${r.water.join(",")}  (yemek stoğu ${g.foodAvailable()}, su ${s.n('water')})');
    final e = g.event;
    print('OLAY ${e.id}: ${e.title.tr}');
    print('  ${e.text(g).tr}');
    for (final o in g.options) print('  [${o.key}] ${o.label.tr}${o.ok(g) ? '' : ' (KİLİTLİ: ${o.hint?.tr ?? '-'})'}');
  }
}
