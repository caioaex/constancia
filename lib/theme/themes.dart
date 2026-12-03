import 'package:material_ui/material_ui.dart';

ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1F6B45),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCEFE3),
    onPrimaryContainer: Color(0xFF0B2A1A),
    secondary: Color(0xFFF5C518),
    onSecondary: Color(0xFF12241A),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF12241A),
    onSurfaceVariant: Color(0xFF4F6357),
    outline: Color(0xFFD8E2DA),
  ),
  scaffoldBackgroundColor: const Color(0xFFF4F7F3),
);

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7FD3A5),
    onPrimary: Color(0xFF0B2A1A),
    primaryContainer: Color(0xFF1D3A2B),
    onPrimaryContainer: Color(0xFFDCEFE3),
    secondary: Color(0xFFF5C518),
    onSecondary: Color(0xFF12241A),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF3B0907),
    surface: Color(0xFF1B2B23),
    onSurface: Color(0xFFE9F2EC),
    onSurfaceVariant: Color(0xFF9DB3A6),
    outline: Color(0xFF2A3D33),
  ),
  scaffoldBackgroundColor: const Color(0xFF0B1410),
);