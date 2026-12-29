import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../widgets/contact_tile.dart';
import '../widgets/id_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus ID'),
        actions: [
          const Icon(Icons.dark_mode_outlined),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Dark mode',
            child: Switch(value: isDark, onChanged: onThemeChanged),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                const IdSection(),
                const SizedBox(height: 16),
                Text(student.bio, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Contact',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                Card.outlined(
                  margin: EdgeInsets.zero,
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  child: Column(
                    children: [
                      ContactTile(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: student.email,
                      ),
                      ContactTile(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: student.phone,
                      ),
                      ContactTile(
                        icon: Icons.code,
                        label: 'GitHub',
                        value: student.github,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
