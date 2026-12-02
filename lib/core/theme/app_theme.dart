import 'package:flutter/material.dart';

import '../l10n/dialect.dart';

class AppColors {
  static const night = Color(0xFF0F1724);
  static const nightSoft = Color(0xFF1B2638);
  static const ivory = Color(0xFFFFFCF5);
  static const cream = Color(0xFFFFF6E3);
  static const creamDeep = Color(0xFFF3E2BE);
  static const brown = Color(0xFF5A3A1B);
  static const brownSoft = Color(0xFF8A6A48);
  static const gold = Color(0xFFF5B83D);
  static const goldDeep = Color(0xFFD9891A);
  static const emerald = Color(0xFF22B573);
  static const emeraldDeep = Color(0xFF13804F);
  static const ruby = Color(0xFFE0483E);
  static const rubyDeep = Color(0xFFB02A22);
  static const sky = Color(0xFF3BA8E0);
  static const skyDeep = Color(0xFF1F78B4);
  static const gem = Color(0xFF2ED3B7);
  static const gemDeep = Color(0xFF128C7E);
  static const purple = Color(0xFF7B4FD6);
  static const tileEmpty = Color(0xFFFFFCF5);
  static const ink = Color(0xFF1E293B);
}

class AppTheme {
  static ThemeData of(Dialect d) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: d.fontFamily,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.emerald, brightness: Brightness.dark),
      scaffoldBackgroundColor: AppColors.night,
      splashFactory: InkSparkle.splashFactory,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: d.fontFamily, bodyColor: Colors.white, displayColor: Colors.white),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder(), TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder()},
      ),
    );
  }

  /// Heavier weight for tiles / wheel letters.
  static TextStyle tile(Dialect d, double size, {Color color = AppColors.ink}) =>
      TextStyle(fontFamily: d.fontFamily, fontSize: size, fontWeight: FontWeight.w800, color: color, height: d.isRtl ? 1.25 : 1.05);

  static TextStyle title(Dialect d, double size, {Color color = Colors.white}) => TextStyle(
    fontFamily: d.fontFamily,
    fontSize: size,
    fontWeight: FontWeight.w900,
    color: color,
    letterSpacing: d.isRtl ? 0 : 0.6,
    shadows: color == Colors.white ? const [Shadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 2))] : null,
  );
}

/// Corner radii used across the app.
class AppRadius {
  static const double card = 22; // popups, sheets, cards
  static const double tile = 12; // list rows, small tiles
  static const double pill = 20; // badges, chips, counters
}

/// Shared text styles: one set for cream popups/sheets, one for dark screens.
/// Font family comes from the theme (Vazirmatn for Sorani, Nunito for Kurmanji).
class AppText {
  // on cream (popups, sheets, settings)
  static const popupTitle = TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.brown);
  static const cardTitle = TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.brown);
  static const sectionLabel = TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.brownSoft);
  static const rowLabel = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.brown);
  static const body = TextStyle(fontSize: 16, height: 1.55, color: AppColors.brownSoft);
  static const bodyStrong = TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w700, color: AppColors.brown);
  static const caption = TextStyle(fontSize: 12.5, color: AppColors.brownSoft);
  // on dark screens and over pictures
  static const onDarkBody = TextStyle(fontSize: 16, height: 1.55, color: Color(0xEEFFFFFF));
  static const onDarkLabel = TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white);
  static const onDarkCaption = TextStyle(fontSize: 13, height: 1.45, color: Color(0xB3FFFFFF));
}

/// Page route with a soft fade + scale used across the app.
class FadeScaleRoute<T> extends PageRouteBuilder<T> {
  FadeScaleRoute({required Widget child, super.opaque = true, Duration duration = const Duration(milliseconds: 420)})
    : super(
        transitionDuration: duration,
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => child,
        transitionsBuilder: (_, a, __, c) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(curved), child: c),
          );
        },
      );
}
