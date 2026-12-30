import 'package:material_ui/material_ui.dart';

const cobalt = Color(0xFF243F91);
const ivory = Color(0xFFF5F3EB);
const charcoal = Color(0xFF26282D);
const lime = Color(0xFFB8CC76);
const stone = Color(0xFFD5D1C5);
const navy = Color(0xFF0F1426);

final _corners = BorderRadius.circular(12);

// One style for both light and dark.
ThemeData _buildTheme(ColorScheme colors) {
  return ThemeData(
    colorScheme: colors,
    appBarTheme: const AppBarThemeData(
      backgroundColor: cobalt,
      foregroundColor: Colors.white,
    ),
    // The switch sits on the blue bar, so it needs its own colours.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? charcoal : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? lime : Colors.white24,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.white),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: _corners,
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: _corners),
      ),
    ),
  );
}

final lightTheme = _buildTheme(
  ColorScheme.fromSeed(seedColor: cobalt).copyWith(
    primary: cobalt,
    onPrimary: Colors.white,
    surface: ivory,
    onSurface: charcoal,
    surfaceContainerLowest: Colors.white,
    outlineVariant: stone,
  ),
);

final darkTheme = _buildTheme(
  ColorScheme.fromSeed(seedColor: cobalt, brightness: Brightness.dark).copyWith(
    primary: const Color(0xFF4A67D6),
    onPrimary: Colors.white,
    surface: navy,
    onSurface: ivory,
    surfaceContainerLowest: const Color(0xFF1A2140),
    outlineVariant: const Color(0xFF303A63),
  ),
);
