import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Available app themes
enum AppThemeMode { tealZen, darkNight, sageGarden, midnightBlue, warmSunset }

/// Theme configuration with name, colors, and brightness
class AppThemeConfig {
  final String name;
  final String emoji;
  final Color seedColor;
  final Brightness brightness;
  final Color? cardColor;

  const AppThemeConfig({
    required this.name,
    required this.emoji,
    required this.seedColor,
    this.brightness = Brightness.light,
    this.cardColor,
  });

  ThemeData toThemeData() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? colorScheme.surface
          : const Color(0xFFF5F5F5),
      cardTheme: CardThemeData(
        color:
            cardColor ??
            (brightness == Brightness.dark
                ? colorScheme.surfaceContainer
                : Colors.white),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: colorScheme.primary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: brightness == Brightness.dark
            ? colorScheme.surfaceContainer
            : Colors.white,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: brightness == Brightness.dark
            ? Colors.grey.shade600
            : Colors.grey.shade400,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
        titleLarge: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
        bodyMedium: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          height: 1.5,
          fontSize: 15,
        ),
        bodySmall: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.55),
          height: 1.4,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// All available themes
const Map<AppThemeMode, AppThemeConfig> appThemes = {
  AppThemeMode.tealZen: AppThemeConfig(
    name: 'Teal Zen',
    emoji: '🧘',
    seedColor: Color(0xFF008080),
  ),
  AppThemeMode.darkNight: AppThemeConfig(
    name: 'Dark Night',
    emoji: '🌙',
    seedColor: Color(0xFF008080),
    brightness: Brightness.dark,
  ),
  AppThemeMode.sageGarden: AppThemeConfig(
    name: 'Sage Garden',
    emoji: '🌿',
    seedColor: Color(0xFF6B8E23),
  ),
  AppThemeMode.midnightBlue: AppThemeConfig(
    name: 'Midnight Blue',
    emoji: '💎',
    seedColor: Color(0xFF1A237E),
    brightness: Brightness.dark,
  ),
  AppThemeMode.warmSunset: AppThemeConfig(
    name: 'Warm Sunset',
    emoji: '🌅',
    seedColor: Color(0xFFE65100),
  ),
};

/// Riverpod provider for theme state
final themeProvider = NotifierProvider<ThemeNotifier, AppThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.tealZen;

  void setTheme(AppThemeMode mode) {
    state = mode;
  }
}
