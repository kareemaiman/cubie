import 'package:flutter/material.dart';

/// Shared palette and widget styling for the whole app, dark and light.
class AppTheme {
  static const Color accent = Color(0xFF8B83FF);

  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final colors = AppPalette.of(brightness);
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness).copyWith(
      primary: colors.accent,
      onPrimary: colors.onAccent,
      secondary: colors.success,
      surface: colors.surface,
      onSurface: colors.ink,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(color: colors.ink, fontSize: 19, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(color: colors.surface, elevation: 0, shape: rounded),
      dialogTheme: DialogThemeData(backgroundColor: colors.surface, shape: rounded),
      drawerTheme: DrawerThemeData(backgroundColor: colors.background),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: colors.surface),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(shape: button, elevation: 0),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          side: BorderSide(color: colors.outline),
          shape: button,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceHigh,
        contentTextStyle: TextStyle(color: colors.ink),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.accent,
        unselectedLabelColor: colors.ink.withValues(alpha: 0.6),
        indicatorColor: colors.accent,
        dividerColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.accent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        thumbColor: colors.accent,
        inactiveTrackColor: colors.outline,
      ),
      dividerTheme: DividerThemeData(color: colors.outline),
    );
  }
}

/// The colors that differ between the two themes.
class AppPalette {
  final Color background, surface, surfaceHigh, outline, ink, accent, onAccent, success;

  const AppPalette._({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.outline,
    required this.ink,
    required this.accent,
    required this.onAccent,
    required this.success,
  });

  static const _dark = AppPalette._(
    background: Color(0xFF100E1C),
    surface: Color(0xFF1B1930),
    surfaceHigh: Color(0xFF26233F),
    outline: Color(0x1FFFFFFF),
    ink: Colors.white,
    accent: AppTheme.accent,
    onAccent: Color(0xFF12102A),
    success: Color(0xFF00E676),
  );

  static const _light = AppPalette._(
    background: Color(0xFFF4F3FA),
    surface: Colors.white,
    surfaceHigh: Color(0xFFE9E7F5),
    outline: Color(0x2617152E),
    ink: Color(0xFF17152E),
    accent: Color(0xFF5448D8),
    onAccent: Colors.white,
    success: Color(0xFF00803F),
  );

  static AppPalette of(Brightness brightness) => brightness == Brightness.dark ? _dark : _light;
}

/// Theme colors by name. `inkNN` is the text color at roughly NN % strength.
extension AppColors on BuildContext {
  AppPalette get _palette => AppPalette.of(Theme.of(this).brightness);
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg => _palette.background;
  Color get surface => _palette.surface;
  Color get surfaceHigh => _palette.surfaceHigh;
  Color get outline => _palette.outline;
  Color get accent => _palette.accent;
  Color get onAccent => _palette.onAccent;
  Color get success => _palette.success;

  Color get ink => _palette.ink;
  // Faint dark text on white needs more strength than faint white on dark
  Color _faded(double dark, double light) => ink.withValues(alpha: _isDark ? dark : light);
  Color get ink70 => _faded(0.70, 0.80);
  Color get ink60 => _faded(0.60, 0.72);
  Color get ink54 => _faded(0.54, 0.66);
  Color get ink38 => _faded(0.38, 0.56);
  Color get ink24 => _faded(0.24, 0.30);
  Color get ink12 => _faded(0.12, 0.14);
  Color get ink10 => _faded(0.10, 0.12);
}
