import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _green = Color(0xFF00796B);
  static const _yellow = Color(0xFFFFC107);
  static const _onYellow = Color(0xFF261A00);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: _green,
      brightness: brightness,
    ).copyWith(
      primary: isLight ? _green : null,
      onPrimary: isLight ? Colors.white : null,
      secondary: _yellow,
      onSecondary: _onYellow,
      secondaryContainer:
          isLight ? const Color(0xFFFFE08A) : const Color(0xFF5C4300),
      onSecondaryContainer: isLight ? _onYellow : const Color(0xFFFFDF9E),
      surface: isLight ? Colors.white : null,
    );

    return ThemeData(
      colorScheme: scheme,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _yellow,
        foregroundColor: _onYellow,
      ),
    );
  }
}
