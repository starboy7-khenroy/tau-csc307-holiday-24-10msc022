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
