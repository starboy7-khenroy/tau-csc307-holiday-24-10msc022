import 'package:material_ui/material_ui.dart';

import '../logic/gpa.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';
import '../widgets/target_card.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  final codeInput = TextEditingController();
  final unitsInput = TextEditingController();
  final List<Course> courses = [];
  String grade = 'A';
  int? editing; // The position of the course being edited.

  // Keeps your courses when you switch tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    codeInput.dispose();
    unitsInput.dispose();
    super.dispose();
  }

  String? validateCode(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter a course code';
    return null;
  }

  String? validateUnits(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter the units';
    final units = int.tryParse(text.trim());
    if (units == null) return 'Use a whole number';
    if (units <= 0) return 'Units must be more than 0';
    return null;
  }

  void clearForm() {
    formKey.currentState!.reset();
    codeInput.clear();
    unitsInput.clear();
  }

  void saveCourse() {
    if (!formKey.currentState!.validate()) return;
    final course = Course(
      code: codeInput.text.trim(),
      units: int.parse(unitsInput.text.trim()),
      grade: grade,
    );
    setState(() {
      if (editing == null) {
        courses.add(course);
      } else {
        courses[editing!] = course;
        editing = null;
      }
    });
    clearForm();
  }

  // Puts a course back into the form.
  void startEdit(int index) {
    final course = courses[index];
    clearForm();
    setState(() {
      editing = index;
      codeInput.text = course.code;
      unitsInput.text = '${course.units}';
      grade = course.grade;
    });
    Scrollable.ensureVisible(
      formKey.currentContext!,
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
      ),
    );
  }

  void cancelEdit() {
    setState(() => editing = null);
    clearForm();
  }

  void removeCourse(int index) {
    final removed = courses[index];
    if (editing == index) cancelEdit();
    setState(() {
      courses.removeAt(index);
      if (editing != null && index < editing!) editing = editing! - 1;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.code} removed'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() {
              final place = index.clamp(0, courses.length);
              courses.insert(place, removed);
              if (editing != null && place <= editing!) editing = editing! + 1;
            }),
          ),
        ),
      );
  }

  Widget resultBox() {
    final totalUnits = courses.fold(0, (sum, course) => sum + course.units);
    final totalPoints = courses.fold(
      0,
      (sum, course) => sum + course.units * gradePoints[course.grade]!,
    );
    final cgpa = calculateGpa(courses);
    const white = TextStyle(color: Colors.white);

    return Container(
      decoration: BoxDecoration(
        color: cobalt,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text('CGPA', style: white),
          Text(
            courses.isEmpty ? '–' : cgpa.toStringAsFixed(2),
            style: const TextStyle(color: Colors.white, fontSize: 48),
          ),
          Text(
            courses.isEmpty
                ? 'Add a course to see your CGPA'
                : '$totalPoints points ÷ $totalUnits units',
            textAlign: TextAlign.center,
            style: white,
          ),
          if (courses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: lime,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                classOfDegree(cgpa),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: charcoal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget courseCard(int index) {
    final course = courses[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => startEdit(index),
        leading: CircleAvatar(
          backgroundColor: lime,
          foregroundColor: charcoal,
          child: Text(
            course.grade,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        title: Text(course.code),
        subtitle: Text('Units: ${course.units}'),
        trailing: IconButton(
          tooltip: 'Remove course',
          icon: const Icon(Icons.delete_outline),
          color: Theme.of(context).colorScheme.error,
          onPressed: () => removeCourse(index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              resultBox(),
              const SizedBox(height: 16),
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: codeInput,
                      validator: validateCode,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Course code',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: unitsInput,
                            validator: validateUnits,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Credit units',
                              errorMaxLines: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            // A new key shows the grade of the tapped course.
                            key: ValueKey(editing),
                            initialValue: grade,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Grade',
                            ),
                            items: [
                              for (final letter in gradePoints.keys)
                                DropdownMenuItem(
                                  value: letter,
                                  child: Text(letter),
                                ),
                            ],
                            onChanged: (letter) =>
                                setState(() => grade = letter!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saveCourse,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(
                        editing == null ? 'Add Course' : 'Save Changes',
                      ),
                    ),
                    if (editing != null)
                      TextButton(
                        onPressed: cancelEdit,
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface,
                        ),
                        child: const Text('Cancel Edit'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (courses.isEmpty)
                const Text('No courses yet.', textAlign: TextAlign.center)
              else ...[
                Text(
                  'Your courses (${courses.length}) · tap one to edit',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
              ],
              for (var i = 0; i < courses.length; i++) courseCard(i),
              if (courses.isNotEmpty) ...[
                const SizedBox(height: 16),
                TargetCard(courses: courses),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
