import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tam sürüm kilidi, tanıtım ve ipucu bayrakları (telefonda saklanır).
///
/// Gerçek ödeme (App Store uygulama içi satın alma) App Store aşamasında
/// `in_app_purchase` paketiyle bağlanacak. O zamana kadar [testMode] açıkken
/// "Tam sürümü aç" düğmesi ödeme almadan kilidi açar (web demosu ve test için).
class Premium extends ChangeNotifier {
  /// Bu günün gecesinden sonra devam etmek için tam sürüm gerekir.
  static const paywallDay = 5;
  static const testMode = true;

  bool unlocked = false;
  bool onboarded = false;
  final Set<String> _tips = {};
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    unlocked = _prefs!.getBool('premium_unlocked') ?? false;
    onboarded = _prefs!.getBool('onboarded') ?? false;
    _tips.addAll(_prefs!.getStringList('tips_seen') ?? const []);
  }

  void finishOnboarding() {
    onboarded = true;
    _prefs?.setBool('onboarded', true);
    notifyListeners();
  }

  bool tipSeen(String id) => _tips.contains(id);

  /// Tanıtım yeniden izlenince oyun içi ipuçları da baştan gösterilir.
  void resetTips() {
    _tips.clear();
    _prefs?.setStringList('tips_seen', const []);
    notifyListeners();
  }

  void seeTip(String id) {
    _tips.add(id);
    _prefs?.setStringList('tips_seen', _tips.toList());
    notifyListeners();
  }

  /// Gece ekranından sonraki güne geçerken paywall gösterilmeli mi?
  bool needsPaywall(int day) => !unlocked && day >= paywallDay;

  /// Satın alma. Test modunda ödeme almadan açar.
  Future<bool> purchase() async {
    if (!testMode) return false; // App Store aşamasında bağlanacak
    unlocked = true;
    await _prefs?.setBool('premium_unlocked', true);
    notifyListeners();
    return true;
  }

  /// Daha önce yapılmış satın almayı geri yükleme (Apple bunu zorunlu tutar).
  Future<bool> restore() async => unlocked;
}

final premium = Premium();
