import '../models/course.dart';

const gradePoints = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0};

double calculateGpa(List<Course> courses) {
  var totalUnits = 0;
  var totalPoints = 0;

  for (final course in courses) {
    totalUnits += course.units;
    totalPoints += course.units * gradePoints[course.grade]!;
  }

  if (totalUnits == 0) return 0;
  return totalPoints / totalUnits;
}

String classOfDegree(double cgpa) {
  // Round to 2 decimals, so the class matches the number on screen.
  final shown = double.parse(cgpa.toStringAsFixed(2));

  if (shown >= 4.5) return 'First Class';
  if (shown >= 3.5) return 'Second Class Upper';
  if (shown >= 2.4) return 'Second Class Lower';
  if (shown >= 1.5) return 'Third Class';
  if (shown >= 1.0) return 'Pass';
  return 'Fail';
}
