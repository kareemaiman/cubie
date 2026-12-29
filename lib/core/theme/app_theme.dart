import 'package:flutter/material.dart';

/// Shared palette and widget styling for the whole app.
class AppTheme {
  static const Color background = Color(0xFF100E1C);
  static const Color surface = Color(0xFF1B1930);
  static const Color surfaceHigh = Color(0xFF26233F);
  static const Color accent = Color(0xFF8B83FF);
  static const Color success = Color(0xFF00E676);
  static const Color outline = Color(0x1FFFFFFF);

  static ThemeData get dark {
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const scheme = ColorScheme.dark(
      primary: accent,
      onPrimary: Color(0xFF12102A),
      secondary: success,
      surface: surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(color: surface, elevation: 0, shape: rounded),
      dialogTheme: DialogThemeData(backgroundColor: surface, shape: rounded),
      drawerTheme: const DrawerThemeData(backgroundColor: background),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: surface),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(shape: button, elevation: 0),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: outline),
          shape: button,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceHigh,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: accent,
        unselectedLabelColor: Colors.white60,
        indicatorColor: accent,
        dividerColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
      sliderTheme: const SliderThemeData(activeTrackColor: accent, thumbColor: accent, inactiveTrackColor: outline),
      dividerTheme: const DividerThemeData(color: outline),
    );
  }
}
