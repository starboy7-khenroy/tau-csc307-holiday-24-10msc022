import 'package:material_ui/material_ui.dart';

const cobalt = Color(0xFF243F91);
const ivory = Color(0xFFF5F3EB);
const charcoal = Color(0xFF26282D);
const lime = Color(0xFFB8CC76);
const stone = Color(0xFFD5D1C5);
const navy = Color(0xFF0F1426);

final _corners = BorderRadius.circular(12);

OutlineInputBorder _fieldBorder(Color color, [double width = 1]) {
  return OutlineInputBorder(
    borderRadius: _corners,
    borderSide: BorderSide(color: color, width: width),
  );
}

// One style for both light and dark.
ThemeData _buildTheme(ColorScheme colors) {
  return ThemeData(
    colorScheme: colors,
    appBarTheme: const AppBarThemeData(
      backgroundColor: cobalt,
      foregroundColor: Colors.white,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white70,
      indicatorColor: lime,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      enabledBorder: _fieldBorder(colors.outlineVariant),
      focusedBorder: _fieldBorder(colors.primary, 2),
      errorBorder: _fieldBorder(colors.error),
      focusedErrorBorder: _fieldBorder(colors.error, 2),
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
