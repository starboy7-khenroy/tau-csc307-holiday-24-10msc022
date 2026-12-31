import 'package:material_ui/material_ui.dart';

const _colors = [
  Color(0xFFB8CC76),
  Color(0xFF6EC6FF),
  Color(0xFFFFB86B),
  Color(0xFFF28CB8),
  Color(0xFF5ED3C0),
];

// The same course code always gets the same colour.
Color courseColor(String course) {
  var number = 0;
  for (final unit in course.replaceAll(' ', '').toUpperCase().codeUnits) {
    number = (number * 7 + unit) % _colors.length;
  }
  return _colors[number];
}
