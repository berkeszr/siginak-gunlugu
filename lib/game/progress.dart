import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'engine.dart';
import 'secrets.dart';

/// Oyunlar arası ilerleme (telefonda saklanır, kayıt silinse de kalır):
/// görülen sonlar, bulunan gizli sahneler, izlenen hikâye günleri, biten oyun sayısı.
/// Zor mod ilk oyun bitince açılır.
class Progress extends ChangeNotifier {
  final Set<String> endings = {};
  final Set<String> secrets = {};
  /// Hikâye olayı görülmüş günler. Video oynatıcı bağlanınca "Atla" düğmesi bunu kullanır.
  final Set<int> storySeen = {};
  /// Gün → oyuncunun izlediği bölüm sürümü (Videolar sekmesindeki arşiv bunu açar).
  final Map<int, String> watched = {};
  int finished = 0;
  SharedPreferences? _prefs;
  // Aynı oyunun sonunu iki kez saymamak için: tohum + gün.
  String? _countedGame;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    endings.addAll(_prefs!.getStringList('endings_seen') ?? const []);
    secrets.addAll(_prefs!.getStringList('secrets_seen') ?? const []);
    storySeen.addAll((_prefs!.getStringList('story_seen') ?? const []).map(int.parse));
    for (final id in _prefs!.getStringList('episodes_watched') ?? const <String>[]) {
      watched[int.parse(id.substring(1, 3))] = id;
    }
    finished = _prefs!.getInt('games_finished') ?? 0;
    _countedGame = _prefs!.getString('last_counted_game');
  }

  bool get hardUnlocked => finished > 0;
  /// Bölüm açıldı: arşivde o günün kilidi açılır. Sonuç klipleri sayılmaz.
  void watch(String id) {
    final d = int.tryParse(id.length > 6 ? id.substring(1, 3) : '');
    if (d == null || !id.contains('_ep') && d != 0 || watched[d] == id) return;
    watched[d] = id;
    _prefs?.setStringList('episodes_watched', watched.values.toList());
    notifyListeners();
  }

  bool seenStory(int day) => storySeen.contains(day);

  /// Her motor eyleminden sonra çağrılır (store.dart).
  void record(Game g) {
    final s = g.s;
    var changed = false;
    if (s.day >= 1 && s.phase != 'intro' && storySeen.add(s.day)) {
      _prefs?.setStringList('story_seen', storySeen.map((d) => '$d').toList());
      changed = true;
    }
    final side = s.flags['side'] as String?;
    if (side != null && secretIds.contains(side) && secrets.add(side)) {
      _prefs?.setStringList('secrets_seen', secrets.toList());
      changed = true;
    }
    if (s.ending != null) {
      if (endings.add(s.ending!)) {
        _prefs?.setStringList('endings_seen', endings.toList());
        changed = true;
      }
      final key = '${s.rng.seed}:${s.day}';
      if (_countedGame != key) {
        _countedGame = key;
        finished++;
        _prefs?.setInt('games_finished', finished);
        _prefs?.setString('last_counted_game', key);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}

final progress = Progress();
