import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'engine.dart';
import 'progress.dart';
import 'scavenge.dart';

/// Tek kayıt yuvası, her eylemden sonra otomatik kayıt (telefonda, internetsiz).
class GameStore extends ChangeNotifier {
  static const _key = 'bunker_game_save_v1';
  Game? game;
  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw != null) {
      try {
        game = Game(GameState.fromJson(jsonDecode(raw) as Map));
      } catch (_) {
        game = null; // eski/bozuk kayıt: yeni oyun
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    final g = game;
    if (g == null) {
      await p.remove(_key);
    } else {
      await p.setString(_key, jsonEncode(g.s.toJson()));
    }
  }

  /// Tanıtım sitesinden gelen Gün 0 seçimi (`?carry=kitchen.0,garage.3`). Varsa ana ekranda düğme çıkar.
  List<(String, int)>? pendingCarry;
  /// Sitede kapak kapanmadan seçilen yığın (A/B). Varsa oyun doğrudan Gün 1'den başlar.
  String? pendingPack;
  /// Siteden yeni gelindi: ana ekran açılınca oyun ekranı kendiliğinden açılır (bir kez).
  bool openOnArrival = false;

  /// Sitede seçilen eşyalarla yeni oyun: Gün 0 eşya toplama atlanır, iki yığın seçimiyle devam eder.
  void startFromCarry() {
    final picks = pendingCarry;
    if (picks == null) return;
    final g = Game.newGame(DateTime.now().microsecondsSinceEpoch % 2000000000);
    g.loadCarry(picks);
    if (pendingPack == 'A' || pendingPack == 'B') g.choosePack(pendingPack!);
    pendingPack = null;
    game = g;
    pendingCarry = null;
    notifyListeners();
    _save();
  }

  bool get inProgress => game != null && game!.s.phase != 'ended';

  void newGame({bool hard = false}) {
    game = Game.newGame(DateTime.now().microsecondsSinceEpoch % 2000000000, hard: hard);
    notifyListeners();
    _save();
  }

  /// Motor eylemini çalıştırır, ekranı yeniler ve kaydeder.
  R act<R>(R Function(Game g) f) {
    final r = f(game!);
    progress.record(game!);
    notifyListeners();
    _save();
    return r;
  }
}

final gameStore = GameStore();
