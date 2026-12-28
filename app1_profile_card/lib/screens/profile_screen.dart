import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../widgets/id_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campus ID')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                const IdCard(),
                const SizedBox(height: 16),
                Text(student.bio, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
