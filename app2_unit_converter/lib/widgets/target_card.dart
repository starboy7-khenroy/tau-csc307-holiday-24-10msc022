import 'package:material_ui/material_ui.dart';

import '../logic/gpa.dart';
import '../models/course.dart';

class TargetCard extends StatefulWidget {
  const TargetCard({super.key, required this.courses});

  final List<Course> courses;

  @override
  State<TargetCard> createState() => _TargetCardState();
}

class _TargetCardState extends State<TargetCard> {
  final formKey = GlobalKey<FormState>();
  final targetInput = TextEditingController();
  final unitsInput = TextEditingController();
  double? target;
  int? unitsLeft;

  @override
  void dispose() {
    targetInput.dispose();
    unitsInput.dispose();
    super.dispose();
  }

  String? validateTarget(String? text) {
    final value = double.tryParse(text?.trim() ?? '');
    if (value == null || !(value > 0 && value <= 5)) {
      return 'Enter above 0, up to 5';
    }
    return null;
  }

  String? validateUnits(String? text) {
    final value = int.tryParse(text?.trim() ?? '');
    if (value == null || value <= 0) return 'Enter a whole number above 0';
    return null;
  }

  // Removes the old answer when you change a box.
  void clearAnswer(String _) => setState(() => target = null);

  void check() {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      target = double.parse(targetInput.text.trim());
      unitsLeft = int.parse(unitsInput.text.trim());
    });
  }

  // Your CGPA if you get A in all the units left.
  String get bestPossible {
    final best = calculateGpa([
      ...widget.courses,
      Course(code: '', units: unitsLeft!, grade: 'A'),
    ]);
    // Round down, so we never promise too much.
    return ((best * 100 + 0.000001).floor() / 100).toStringAsFixed(2);
  }

  String get answer {
    final needed = requiredGpa(
      courses: widget.courses,
      target: target!,
      unitsLeft: unitsLeft!,
    );
    if (needed <= 0) return 'You will reach this target with any grades.';
    if (needed > 5.000001) {
      return 'Not possible. The best you can reach is $bestPossible.';
    }

    // Round up, so the number shown is always enough.
    final shown = ((needed * 100 - 0.000001).ceil() / 100).toStringAsFixed(2);
    return 'You need an average GPA of $shown in your next $unitsLeft units.';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Target CGPA',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: targetInput,
                validator: validateTarget,
                onChanged: clearAnswer,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'CGPA you want'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: unitsInput,
                validator: validateUnits,
                onChanged: clearAnswer,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Units left'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: check,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
                child: const Text('Check Target'),
              ),
              if (target != null) ...[
                const SizedBox(height: 12),
                Text(answer, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
