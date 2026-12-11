import 'package:flutter/material.dart';

/// Renk paleti — STYLE bloğundan (beton gri, zeytin yeşili, okr, pas).
/// Kural: A seçeneği her yerde [ochre], B her yerde [rust]. Kabuk koyu, renk içerikten gelir.
class Palette {
  static const concrete = Color(0xFF2B2A27);
  static const concreteLight = Color(0xFF3A3833);
  static const concreteDark = Color(0xFF1E1D1B);
  static const olive = Color(0xFF6B7041);
  static const oliveLight = Color(0xFFA9B06B); // koyu zeminde okunur zeytin (yazı için)
  static const ochre = Color(0xFFE8B84A);
  static const rust = Color(0xFFA2532E);
  static const paper = Color(0xFFEDE6D6);
  static const paperDim = Color(0xFFB9B2A3);
  static const ink = Color(0xFF1B1A18);
  static const crisis = Color(0xFFD8473A);

  static const optionA = ochre;
  static const optionB = rust;
  static Color option(String key) => key == 'A' ? optionA : optionB;
  static Color onOption(String key) => key == 'A' ? ink : paper;

  /// Akıl sağlığı bantları: Sakin / Gergin / Çöküşte / Kriz
  static Color band(String band) => switch (band) {
        'calm' => oliveLight,
        'tense' => ochre,
        'breaking' => rust,
        _ => crisis,
      };

  /// Envanter kategorileri için yer tutucu renkleri
  static Color category(String c) => switch (c) {
        'food' => const Color(0xFF8A6A3A),
        'water' => const Color(0xFF4F6E78),
        'light' => const Color(0xFFB08A2E),
        'medical' => const Color(0xFF7A3B36),
        'morale' => const Color(0xFF5E5A7A),
        'tool' => const Color(0xFF5A5F4A),
        'defense' => const Color(0xFF4A4642),
        'expedition' => olive,
        _ => concreteLight,
      };
}

/// Hareket: 250–500 ms, yumuşak yay eğrisi. "Animasyonları azalt" açıksa süre sıfırlanır.
class Motion {
  static const fast = Duration(milliseconds: 250);
  static const medium = Duration(milliseconds: 380);
  static const slow = Duration(milliseconds: 500);
  static const curve = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;

  static bool reduced(BuildContext c) => MediaQuery.maybeOf(c)?.disableAnimations ?? false;
  static Duration of(BuildContext c, Duration d) => reduced(c) ? Duration.zero : d;
}

class Fonts {
  static const display = 'SpecialElite';
  static const body = 'Inter';
}

/// Yazı stilleri — ekranlar yalnızca bunları kullanır.
class TextStyles {
  static const display = TextStyle(fontFamily: Fonts.display, fontSize: 34, height: 1.05, color: Palette.paper);
  static const title = TextStyle(fontFamily: Fonts.display, fontSize: 24, height: 1.1, color: Palette.paper);
  static const heading = TextStyle(fontFamily: Fonts.body, fontSize: 18, fontWeight: FontWeight.w800, color: Palette.paper);
  static const body = TextStyle(fontFamily: Fonts.body, fontSize: 15, height: 1.45, color: Palette.paper);
  static const bodyDim = TextStyle(fontFamily: Fonts.body, fontSize: 14, height: 1.4, color: Palette.paperDim);
  static const label = TextStyle(fontFamily: Fonts.body, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Palette.paperDim);
  static const button = TextStyle(fontFamily: Fonts.body, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.3);
  static const typewriter = TextStyle(fontFamily: Fonts.display, fontSize: 18, height: 1.5, color: Palette.ink);
}

class Radii {
  static const card = 18.0;
  static const chip = 10.0;
}

/// Dokunma alanı en az 48 px.
const double kMinTap = 48;

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: Palette.ochre,
    onPrimary: Palette.ink,
    secondary: Palette.olive,
    onSecondary: Palette.paper,
    surface: Palette.concreteLight,
    onSurface: Palette.paper,
    error: Palette.crisis,
  );
  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.concrete,
    fontFamily: Fonts.body,
    textTheme: const TextTheme(
      displaySmall: TextStyles.display,
      titleLarge: TextStyles.title,
      titleMedium: TextStyles.heading,
      bodyMedium: TextStyles.body,
      labelSmall: TextStyles.label,
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, foregroundColor: Palette.paper, elevation: 0),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.concreteDark,
      indicatorColor: Palette.ochre.withValues(alpha: 0.18),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: Fonts.body,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.selected) ? Palette.ochre : Palette.paperDim,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? Palette.ochre : Palette.paperDim,
          )),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.concreteLight,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.paper,
      contentTextStyle: TextStyle(fontFamily: Fonts.body, color: Palette.ink),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Günler geçtikçe koyulaşan tema. 0 = Gün 1 (sıcak, normal), 1 = Gün 20 (soğuk, karanlık).
/// Oyun ekranı değeri ağaca koyar; arka plan, görseller ve kâğıt kartlar buna göre kararır.
class Gloom extends InheritedWidget {
  final double value;
  const Gloom({super.key, required this.value, required super.child});

  static double of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Gloom>()?.value ?? 0;

  /// Gün 1'de 0, Gün 20'de 1. Kurtarılış sonlarında ışık biraz geri gelir.
  static double forDay(int day, {String? ending}) {
    final g = ((day - 1) / 19).clamp(0.0, 1.0);
    return (ending == 'rescued' || ending == 'rescued_losses') ? g * 0.35 : g;
  }

  @override
  bool updateShouldNotify(Gloom old) => old.value != value;

  /// Görsel filtresi: doygunluk %65'e kadar, parlaklık %28'e kadar düşer; ton hafif soğur.
  static ColorFilter? filter(double g) {
    if (g <= 0.01) return null;
    final s = 1 - 0.65 * g, b = 1 - 0.28 * g;
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    List<double> row(double r0, double g0, double b0) => [r0 * b, g0 * b, b0 * b, 0];
    return ColorFilter.matrix([
      ...row(lr * (1 - s) + s, lg * (1 - s), lb * (1 - s)), -6 * g,
      ...row(lr * (1 - s), lg * (1 - s) + s, lb * (1 - s)), 0,
      ...row(lr * (1 - s), lg * (1 - s), lb * (1 - s) + s), 10 * g,
      0, 0, 0, 1, 0,
    ]);
  }

  /// Arka plan degradesi: beton grisinden neredeyse siyaha.
  static List<Color> background(double g) => [
        Color.lerp(Palette.concreteLight, const Color(0xFF1C1D20), g)!,
        Color.lerp(Palette.concrete, const Color(0xFF131416), g)!,
        Color.lerp(Palette.concreteDark, const Color(0xFF09090A), g)!,
      ];

  /// Kâğıt kartın rengi: krem → soluk, kirli gri.
  static Color paper(double g) => Color.lerp(Palette.paper, const Color(0xFFC4BDAE), g * 0.85)!;
}
