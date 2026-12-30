import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../models/transaction.dart';
import '../widgets/balance_summary.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> transactions = [];

  double total({required bool isExpense}) {
    return transactions
        .where((item) => item.isExpense == isExpense)
        .fold(0, (sum, item) => sum + item.amount);
  }

  Future<void> openAddScreen() async {
    // Waits here until the Add screen sends something back.
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
    );
    if (result == null || !mounted) return;
    setState(() {
      transactions.add(result);
      transactions.sort((a, b) => b.date.compareTo(a.date));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Wallet')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            // Row 0 is the summary. The other rows are the records.
            itemCount: transactions.isEmpty ? 2 : transactions.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: BalanceSummary(
                    income: total(isExpense: false),
                    expenses: total(isExpense: true),
                  ),
                );
              }
              if (transactions.isEmpty) {
                return const Text(
                  'No transactions yet.',
                  textAlign: TextAlign.center,
                );
              }
              final item = transactions[index - 1];
              final sign = item.isExpense ? '-' : '+';
              final day = item.date;
              return Card(
                child: ListTile(
                  title: Text(item.title),
                  subtitle: Text(
                    '${item.category}, ${day.day}/${day.month}/${day.year}',
                  ),
                  trailing: Text('$sign${naira(item.amount)}'),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: openAddScreen,
            child: const Text('Add Transaction'),
          ),
        ),
      ),
    );
  }
}
