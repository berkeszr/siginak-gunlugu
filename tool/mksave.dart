// Test için kayıt üretir: bot oyunu [gün] gecesine kadar oynar ve kaydı JSON olarak yazdırır.
// Kullanım: dart run tool/mksave.dart 10 > save.json
import 'dart:convert';
import '../lib/game/engine.dart';
import '../lib/game/scavenge.dart';
import 'sim.dart' show botEvening, botScavenge;

void main(List<String> a) {
  final target = a.isEmpty ? 10 : int.parse(a.first);
  for (var seed = 1; seed < 500; seed++) {
    final g = Game.newGame(seed * 101);
    final bot = Rng(seed);
    g.startScavenge();
    botScavenge(g);
    g.choosePack('A');
    while (g.s.phase != 'ended') {
      final r = g.suggestRation();
      g.applyRation(r.food, r.water);
      final ok = g.options.where((o) => o.ok(g)).toList();
      g.choose(bot.pick(ok).key);
      g.finishResult();
      if (g.s.phase == 'ended') break;
      botEvening(g, bot);
      g.endDay();
      if (g.day == target && g.s.ending == null) {
        print(jsonEncode(g.s.toJson()));
        return;
      }
      g.nextDay();
    }
  }
}
