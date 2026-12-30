import 'package:material_ui/material_ui.dart';

const cobalt = Color(0xFF243F91);
const ivory = Color(0xFFF5F3EB);
const charcoal = Color(0xFF26282D);
const lime = Color(0xFFB8CC76);
const darkSurface = Color(0xFF1B1D22);

final lightTheme = ThemeData(
  appBarTheme: const AppBarThemeData(backgroundColor: ivory),
  colorScheme: ColorScheme.fromSeed(seedColor: cobalt).copyWith(
    primary: cobalt,
    onPrimary: Colors.white,
    surface: ivory,
    onSurface: charcoal,
    surfaceContainerLowest: Colors.white,
  ),
);

final darkTheme = ThemeData(
  appBarTheme: const AppBarThemeData(backgroundColor: darkSurface),
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: cobalt,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFFAFC0FF),
        onPrimary: const Color(0xFF10225C),
        surface: darkSurface,
        onSurface: ivory,
        surfaceContainerLowest: const Color(0xFF272A32),
      ),
);
