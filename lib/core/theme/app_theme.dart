import 'package:material_ui/material_ui.dart';

/// App-wide theme. Change colors here; nothing else hard-codes them.
abstract final class AppTheme {
  // Coffee palette: cream surface, espresso browns, caramel accent.
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3B2A20),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFA8693A),
    onSecondary: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F4EE),
    onSurface: Color(0xFF2B1D14),
    onSurfaceVariant: Color(0xFF7A6455),
    surfaceContainerHighest: Color(0xFFEBE5DA),
    outline: Color(0x4D000000),
    outlineVariant: Color(0x1F000000),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFF2E8DC),
    onPrimary: Color(0xFF1C1613),
    secondary: Color(0xFFD9A066),
    onSecondary: Color(0xFF1C1613),
    surface: Color(0xFF1C1613),
    onSurface: Color(0xFFF2E8DC),
    onSurfaceVariant: Color(0xFFBFA996),
    surfaceContainerHighest: Color(0xFF2E2520),
    outline: Color(0x4DFFFFFF),
    outlineVariant: Color(0x24FFFFFF),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
  );

  static ThemeData get light => _build(_lightScheme);
  static ThemeData get dark => _build(_darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}
