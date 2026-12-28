import 'package:material_ui/material_ui.dart';

import '../models/student.dart';

class IdCard extends StatelessWidget {
  const IdCard({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final initials = student.fullName
        .split(' ')
        .take(2)
        .map((n) => n[0])
        .join();

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              child: Text(initials, style: text.headlineMedium),
            ),
            const SizedBox(height: 16),
            Text(
              student.fullName,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(student.matricNumber, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(student.department),
            Text(student.level),
          ],
        ),
      ),
    );
  }
}
