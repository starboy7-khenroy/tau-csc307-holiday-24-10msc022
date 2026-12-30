import 'package:material_ui/material_ui.dart';

import 'converter_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Campus Calc'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Convert'),
              Tab(text: 'CGPA'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ConverterTab(),
            Center(child: Text('CGPA calculator goes here')),
          ],
        ),
      ),
    );
  }
}
