import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';

/// Supabase ile tek temas noktası. Durum değişiklikleri yalnızca "game" sunucu fonksiyonundan geçer.
class GameApi extends ChangeNotifier {
  final SupabaseClient db = Supabase.instance.client;
  GameState? state;
  List<Episode> episodes = [];
  Map<String, Item> items = {};
  Map<String, GameEvent> events = {};
  List<Map<String, dynamic>> lootTables = [];
  List<Map<String, dynamic>> recipes = [];
  String? error;
  bool busy = false;

  Future<void> bootstrap() async {
    if (db.auth.currentSession == null) await db.auth.signInAnonymously();
    final r = await Future.wait([
      db.from('episodes').select().order('day_no'),
      db.from('items').select().order('sort_order'),
      db.from('events').select(),
      db.from('loot_tables').select(),
      db.from('recipes').select(),
    ]);
    episodes = (r[0] as List).map((e) => Episode.fromJson(e)).toList();
    items = {for (final i in (r[1] as List)) i['id'] as String: Item.fromJson(i)};
    events = {for (final e in (r[2] as List)) e['id'] as String: GameEvent.fromJson(e)};
    lootTables = List<Map<String, dynamic>>.from(r[3] as List);
    recipes = List<Map<String, dynamic>>.from(r[4] as List);
    await call({'action': 'state'});
    await loadChoices();
  }

  /// Oyuncunun kendi seçimleri (gün → A/B). RLS yalnızca kendi satırlarını okutur.
  Map<int, String> choices = {};
  Future<void> loadChoices() async {
    final uid = db.auth.currentUser?.id;
    if (uid == null) return;
    final rows = await db.from('choices').select('day_no, option_key').eq('user_id', uid);
    choices = {for (final c in (rows as List)) c['day_no'] as int: c['option_key'] as String};
    notifyListeners();
  }

  /// Bu bölüm için oynatılacak sürüm: bir önceki günün seçimi belirler.
  EpisodeMedia mediaFor(Episode e) => e.media(choices[e.dayNo - 1]);

  /// Sunucu fonksiyonunu çağırır; hata metnini [error]'a yazar.
  Future<GameResult?> call(Map<String, dynamic> body) async {
    busy = true; error = null; notifyListeners();
    try {
      final res = await db.functions.invoke('super-handler', body: body);
      final data = res.data as Map<String, dynamic>;
      if (data['error'] != null) { error = data['error'] as String; return null; }
      final g = GameResult.fromJson(data);
      state = g.state;
      return g;
    } on FunctionException catch (e) {
      error = (e.details is Map ? (e.details as Map)['error'] : null)?.toString() ?? e.toString();
      return null;
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      busy = false; notifyListeners();
    }
  }

  Future<GameResult?> choose(String option) async {
    final r = await call({'action': 'choose', 'option': option});
    if (r != null) await loadChoices();
    return r;
  }
  Future<GameResult?> ration(List<String> food, List<String> water) => call({'action': 'ration', 'food': food, 'water': water});
  Future<GameResult?> useItem(String item, List<String> users) => call({'action': 'use_item', 'item': item, 'users': users});
  Future<GameResult?> treat(String patient, String? item) => call({'action': 'treat', 'patient': patient, 'item': item});
  Future<GameResult?> craft(String recipe) => call({'action': 'craft', 'recipe': recipe});
  Future<GameResult?> expedition(String char, String location) => call({'action': 'expedition', 'char': char, 'location': location});
  Future<GameResult?> endDay() => call({'action': 'end_day'});
  Future<GameResult?> newGame() => call({'action': 'new_game'});

  Episode? episodeForDay(int day) {
    for (final e in episodes) {
      if (e.dayNo == day) return e;
    }
    return null;
  }
}
