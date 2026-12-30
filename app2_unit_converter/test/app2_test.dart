import 'package:app2_unit_converter/logic/converter.dart';
import 'package:app2_unit_converter/logic/gpa.dart';
import 'package:app2_unit_converter/models/course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts 100 °C to 212 °F', () {
    expect(convert(100, '°C', '°F'), 212);
  });

  test('converts 1 m to feet', () {
    expect(convert(1, 'm', 'ft'), closeTo(3.2808, 0.0001));
  });

  test('calculates GPA using course units', () {
    const courses = [
      Course(code: 'CSC307', units: 3, grade: 'A'),
      Course(code: 'GST301', units: 2, grade: 'C'),
    ];
    expect(calculateGpa(courses), 4.2);
  });

  test('gives 0 when there are no courses', () {
    expect(calculateGpa([]), 0);
  });
}
