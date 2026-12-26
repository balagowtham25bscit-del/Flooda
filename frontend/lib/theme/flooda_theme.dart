import 'package:material_ui/material_ui.dart';

/// Semantic color tokens and Material 3 theme definitions for FLOODA.
class FloodaColors {
  FloodaColors._();

  // Brand & Hydro Palette
  static const Color oceanDeep = Color(0xFF0A4D8C);
  static const Color hydroBlue = Color(0xFF0077B6);
  static const Color aquaCyan = Color(0xFF00B4D8);
  static const Color skyMist = Color(0xFF90E0EF);

  // Disaster Severity Semantics
  static const Color safeEmerald = Color(0xFF10B981);
  static const Color watchAmber = Color(0xFFF59E0B);
  static const Color warningOrange = Color(0xFFF97316);
  static const Color criticalRed = Color(0xFFEF4444);

  // Light Surfaces
  static const Color lightBackground = Color(0xFFF4F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEAF1F8);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Dark Surfaces
  static const Color darkBackground = Color(0xFF09111E);
  static const Color darkSurface = Color(0xFF111C2E);
  static const Color darkSurfaceAlt = Color(0xFF18263D);
  static const Color darkBorder = Color(0xFF233552);
}

class FloodaTheme {
  FloodaTheme._();

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: FloodaColors.hydroBlue,
      brightness: Brightness.light,
      primary: FloodaColors.hydroBlue,
      secondary: FloodaColors.aquaCyan,
      error: FloodaColors.criticalRed,
      surface: FloodaColors.lightSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FloodaColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: FloodaColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FloodaColors.lightBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FloodaColors.lightSurface,
        indicatorColor: FloodaColors.hydroBlue.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? FloodaColors.hydroBlue
                : const Color(0xFF64748B),
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: FloodaColors.aquaCyan,
      brightness: Brightness.dark,
      primary: FloodaColors.aquaCyan,
      secondary: FloodaColors.skyMist,
      error: FloodaColors.criticalRed,
      surface: FloodaColors.darkSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FloodaColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: FloodaColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FloodaColors.darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FloodaColors.darkSurface,
        indicatorColor: FloodaColors.aquaCyan.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? FloodaColors.aquaCyan
                : const Color(0xFF94A3B8),
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
