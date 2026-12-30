import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_summary.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> transactions = [];
  String filter = 'All';

  double total({required bool isExpense}) {
    return transactions
        .where((item) => item.isExpense == isExpense)
        .fold(0, (sum, item) => sum + item.amount);
  }

  List<Transaction> get shown {
    if (filter == 'All') return transactions;
    if (filter == 'Income') {
      return transactions.where((item) => !item.isExpense).toList();
    }
    if (filter == 'Expense') {
      return transactions.where((item) => item.isExpense).toList();
    }
    return transactions.where((item) => item.category == filter).toList();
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

  void delete(Transaction item) {
    final index = transactions.indexOf(item);
    setState(() => transactions.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() {
              transactions.insert(index.clamp(0, transactions.length), item);
            }),
          ),
        ),
      );
  }

  Widget filterPicker() {
    return DropdownButtonFormField<String>(
      initialValue: filter,
      decoration: const InputDecoration(labelText: 'Show'),
      items: [
        for (final name in [
          'All',
          'Income',
          'Expense',
          'Food',
          'Transport',
          'Data',
          'Other',
        ])
          DropdownMenuItem(value: name, child: Text(name)),
      ],
      onChanged: (name) => setState(() => filter = name!),
    );
  }

  Widget row(Transaction item) {
    final sign = item.isExpense ? '-' : '+';
    final day = item.date;
    final error = Theme.of(context).colorScheme.error;

    return Dismissible(
      key: ObjectKey(item),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => delete(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: error),
      ),
      child: Card(
        child: ListTile(
          title: Text(item.title),
          subtitle: Text(
            '${item.category}, ${day.day}/${day.month}/${day.year}',
          ),
          trailing: Text(
            '$sign${naira(item.amount)}',
            style: TextStyle(
              fontSize: 16,
              color: item.isExpense ? error : lime,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = shown;

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Wallet')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            // Row 0 is the summary and filter. The rest are records.
            itemCount: list.isEmpty ? 2 : list.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  children: [
                    BalanceSummary(
                      income: total(isExpense: false),
                      expenses: total(isExpense: true),
                    ),
                    const SizedBox(height: 16),
                    filterPicker(),
                    const SizedBox(height: 16),
                  ],
                );
              }
              if (list.isEmpty) {
                return Text(
                  transactions.isEmpty
                      ? 'No transactions yet. Tap Add Transaction.'
                      : 'Nothing matches this filter.',
                  textAlign: TextAlign.center,
                );
              }
              return row(list[index - 1]);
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
