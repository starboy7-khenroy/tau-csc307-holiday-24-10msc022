import 'package:material_ui/material_ui.dart';

import 'models/student.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus ID',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(title: const Text('Campus ID')),
        body: Center(child: Text(student.fullName)),
      ),
    );
  }
}
