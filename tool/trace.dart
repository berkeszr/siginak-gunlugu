import '../lib/game/engine.dart';
import 'sim.dart' show botEvening;
void main(List<String> a) {
  final g = Game.newGame(int.parse(a.first));
  final bot = Rng(5);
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
    final st = g.s.chars.values.map((c) => '${c.id[0]}:L${c.level} h${c.hunger} t${c.thirst} s${c.sanity}${c.away ? ' away' : ''}').join(' | ');
    print('D${g.day} ${g.s.eventId}/${g.s.flags['chosen']} food ${g.s.n('canned')} water ${g.s.n('water')} r=${r.food.length}/${r.water.length} :: $st');
    for (final t in g.s.night) { if (t.tr != '—') print('     ${t.tr}'); }
    g.nextDay();
  }
  print('END ${g.s.ending} day ${g.day}');
}
