import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'music_stub.dart' if (dart.library.js_interop) 'music_web.dart' as impl;

/// Arka plan müziği (Higgsfield CDN, döngü). İlk dokunuşta başlar (tarayıcı kuralı),
/// video açıkken ve uygulama arka plandayken susar. Aç/kapa tercihi saklanır; site de aynı kaydı okur.
class Music extends ChangeNotifier with WidgetsBindingObserver {
  static const _key = 'music_on';
  bool on = true;
  bool _touched = false, _hidden = false;
  int _holds = 0;
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    on = _prefs!.getBool(_key) ?? true;
    WidgetsBinding.instance.addObserver(this);
  }

  void _sync() => on && _touched && !_hidden && _holds == 0 ? impl.play() : impl.pause();

  /// Her dokunuşta çağrılır; ilkinde (ya da tarayıcı durdurduysa) müziği başlatır.
  void touch() {
    _touched = true;
    _sync();
  }

  void toggle() {
    on = !on;
    _prefs?.setBool(_key, on);
    _sync();
    notifyListeners();
  }

  /// Video oynatıcı açılınca [hold], kapanınca [release].
  void hold() {
    _holds++;
    _sync();
  }

  void release() {
    if (_holds > 0) _holds--;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _hidden = state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
    _sync();
  }
}

final music = Music();
