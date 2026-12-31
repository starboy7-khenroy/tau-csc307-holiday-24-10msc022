import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';

class IdCard extends StatelessWidget {
  const IdCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = student.fullName
        .split(' ')
        .take(2)
        .map((n) => n[0])
        .join();

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: cobalt,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Thomas Adewumi University',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Student ID Card',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 48,
                  backgroundColor: lime,
                  foregroundColor: charcoal,
                  child: Text(initials, style: const TextStyle(fontSize: 32)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  student.fullName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _detail('Matric No.', student.matricNumber),
                _detail('Department', student.department),
                _detail('Level', student.level),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Builder(
      builder: (context) {
        final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
        final name = Text(label);
        final answer = Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        );

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: SizedBox(
            width: double.infinity,
            // Big text: value under the label. Normal text: side by side.
            child: bigText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, answer],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      name,
                      const SizedBox(width: 16),
                      Flexible(child: answer),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
