import 'package:material_ui/material_ui.dart';

const cobalt = Color(0xFF243F91);
const ivory = Color(0xFFF5F3EB);
const charcoal = Color(0xFF26282D);
const lime = Color(0xFFB8CC76);

final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: cobalt).copyWith(
    primary: cobalt,
    onPrimary: Colors.white,
    surface: ivory,
    onSurface: charcoal,
    surfaceContainerLowest: Colors.white,
  ),
);

final darkTheme = ThemeData(
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: cobalt,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFFAFC0FF),
        onPrimary: const Color(0xFF10225C),
        surface: const Color(0xFF1B1D22),
        onSurface: ivory,
        surfaceContainerLowest: const Color(0xFF272A32),
      ),
);
