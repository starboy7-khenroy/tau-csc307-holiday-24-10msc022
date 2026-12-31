import 'package:material_ui/material_ui.dart';

const cobalt = Color(0xFF243F91);
const ivory = Color(0xFFF5F3EB);
const charcoal = Color(0xFF26282D);
const lime = Color(0xFFB8CC76);
const navy = Color(0xFF0F1426);
const navyCard = Color(0xFF1A2140);
const navyBorder = Color(0xFF303A63);
const brightBlue = Color(0xFF4A67D6);

final _corners = BorderRadius.circular(12);

final _colors =
    ColorScheme.fromSeed(
      seedColor: cobalt,
      brightness: Brightness.dark,
    ).copyWith(
      primary: brightBlue,
      onPrimary: Colors.white,
      surface: navy,
      onSurface: ivory,
      surfaceContainerLowest: navyCard,
      outlineVariant: navyBorder,
    );

OutlineInputBorder _fieldBorder(Color color, [double width = 1]) {
  return OutlineInputBorder(
    borderRadius: _corners,
    borderSide: BorderSide(color: color, width: width),
  );
}

final appTheme = ThemeData(
  colorScheme: _colors,
  appBarTheme: const AppBarThemeData(
    backgroundColor: cobalt,
    foregroundColor: Colors.white,
  ),
  inputDecorationTheme: InputDecorationThemeData(
    filled: true,
    fillColor: navyCard,
    enabledBorder: _fieldBorder(navyBorder),
    focusedBorder: _fieldBorder(brightBlue, 2),
    errorBorder: _fieldBorder(_colors.error),
    focusedErrorBorder: _fieldBorder(_colors.error, 2),
  ),
  cardTheme: CardThemeData(
    color: navyCard,
    shape: RoundedRectangleBorder(
      borderRadius: _corners,
      side: const BorderSide(color: navyBorder),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: _corners),
    ),
  ),
);
