import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// "Diğer oyuncular ne seçti": hikâye günlerinin A/B seçimleri (Supabase `vote_story`, docs/oyuncu_yuzdeleri.sql).
/// Oyuncu başına gün başına ilk seçim sayılır. İnternet, tablo ya da sunucu yoksa hiçbir şey gösterilmez.
class Crowd {
  /// Bu sayının altında yüzde gösterilmez (3 kişiyle "%67" demek yanıltıcı olur).
  static const minVotes = 10;
  static bool _off = false;
  static Future<void>? _signIn;

  static Future<(int, int)?> vote(int day, String key) async {
    if (_off || (key != 'A' && key != 'B')) return null;
    try {
      final db = Supabase.instance.client;
      if (db.auth.currentSession == null) {
        await (_signIn ??= db.auth.signInAnonymously()).timeout(const Duration(seconds: 8));
      }
      final r = await db.rpc('vote_story', params: {'p_day': day, 'p_key': key}).timeout(const Duration(seconds: 8)) as Map;
      return ((r['A'] as num).toInt(), (r['B'] as num).toInt());
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202') _off = true; // fonksiyon kurulmamış
      return null;
    } catch (_) {
      _signIn = null;
      return null;
    }
  }
}

class CrowdCard extends StatefulWidget {
  final int day;
  final String choice, labelA, labelB;
  const CrowdCard({super.key, required this.day, required this.choice, required this.labelA, required this.labelB});
  @override
  State<CrowdCard> createState() => _CrowdCardState();
}

class _CrowdCardState extends State<CrowdCard> {
  late final Future<(int, int)?> _f = Crowd.vote(widget.day, widget.choice);

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _f,
        builder: (context, snap) => AnimatedSize(
          duration: Motion.of(context, Motion.medium),
          alignment: Alignment.topCenter,
          child: snap.data == null ? const SizedBox(width: double.infinity) : _card(snap.data!),
        ),
      );

  Widget _card((int, int) v) {
    final (a, b) = v;
    final total = a + b;
    if (total < Crowd.minVotes) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(lang.pick('Bu kararı veren ilk oyunculardansın.', 'You\'re one of the first players to face this choice.'), style: TextStyles.bodyDim),
      );
    }
    final pa = (a * 100 / total).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BdCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lang.pick('Diğer oyuncular ne seçti? · $total oyuncu', 'What did others choose? · $total players'), style: TextStyles.bodyDim),
          const SizedBox(height: 10),
          _bar('A', widget.labelA, pa, Palette.ochre),
          const SizedBox(height: 10),
          _bar('B', widget.labelB, 100 - pa, Palette.rust),
        ]),
      ),
    );
  }

  Widget _bar(String k, String label, int pct, Color c) {
    final mine = widget.choice == k;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(label, style: TextStyles.body.copyWith(fontWeight: mine ? FontWeight.w800 : FontWeight.w400))),
        const SizedBox(width: 8),
        Text(lang.pick('%$pct', '$pct%'), style: TextStyles.body.copyWith(fontWeight: FontWeight.w800)),
      ]),
      const SizedBox(height: 4),
      ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: pct / 100),
          duration: Motion.of(context, Motion.slow),
          curve: Motion.curve,
          builder: (_, x, __) => LinearProgressIndicator(value: x, minHeight: 10, color: c, backgroundColor: Palette.concreteDark),
        ),
      ),
    ]);
  }
}
