import 'package:flutter/material.dart';

/// Clearspace identity: calm technology — off-white, graphite, soft teal.
class ClearspaceTheme {
  static const Color offWhite = Color(0xFFF4F3EE);
  static const Color white = Color(0xFFFFFFFF);
  static const Color graphite = Color(0xFF2E3234);
  static const Color graphiteSoft = Color(0xFF6A7073);
  static const Color teal = Color(0xFF6FB7AE);
  static const Color tealDeep = Color(0xFF4A8B83);
  static const Color warn = Color(0xFFB07C24);

  static bool _hasArabic(String s) =>
      s.runes.any((r) => (r >= 0x0600 && r <= 0x06FF) || (r >= 0xFB50 && r <= 0xFEFF));

  static TextStyle text(BuildContext context, String sample,
      {double size = 15, FontWeight weight = FontWeight.w400, Color? color, double? height}) {
    final family = _hasArabic(sample) ? 'PlexArabic' : 'Inter';
    return TextStyle(
        fontFamily: family, fontSize: size, fontWeight: weight, color: color, height: height);
  }

  /// Monospace numerals (storage figures) — IBM Plex Mono.
  static TextStyle mono(BuildContext context,
      {double size = 15, FontWeight weight = FontWeight.w500, Color? color}) {
    return TextStyle(
        fontFamily: 'PlexMono', fontSize: size, fontWeight: weight, color: color);
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: offWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        primary: graphite,
        secondary: tealDeep,
        surface: white,
        onSurface: graphite,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: offWhite,
        foregroundColor: graphite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700, color: graphite),
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: graphite, foregroundColor: white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: graphite,
        unselectedItemColor: graphiteSoft,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
