import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../logic/storage.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_summary.dart';
import '../widgets/category_bars.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> transactions = [];
  String filter = 'All';
  bool isLoading = true;
  bool canSave = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final saved = await loadTransactions();
      if (!mounted) return;
      setState(() {
        transactions.addAll(saved);
        transactions.sort((a, b) => b.date.compareTo(a.date));
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Do not save over data that could not be read.
      setState(() {
        canSave = false;
        isLoading = false;
      });
      showMessage('Could not load your saved records.');
    }
  }

  Future<void> save() async {
    if (!canSave) return;
    try {
      final ok = await saveTransactions(List.of(transactions));
      if (!ok && mounted) showMessage('Could not save. Try again.');
    } catch (_) {
      if (mounted) showMessage('Could not save. Try again.');
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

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
    save();
  }

  void delete(Transaction item) {
    final index = transactions.indexOf(item);
    setState(() => transactions.removeAt(index));
    save();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                transactions.insert(index.clamp(0, transactions.length), item);
              });
              save();
            },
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
          'Allowance',
          'Gift',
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
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final details = Text(
      '${item.category}, ${day.day}/${day.month}/${day.year}',
    );
    final amount = Text(
      '$sign${naira(item.amount)}',
      style: TextStyle(fontSize: 16, color: item.isExpense ? error : lime),
    );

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
          // Big text: the amount moves below, so words get the full width.
          subtitle: bigText
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [details, amount],
                )
              : details,
          trailing: bigText ? null : amount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = shown;

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Wallet')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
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
                          CategoryBars(transactions: transactions),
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
            onPressed: isLoading ? null : openAddScreen,
            child: const Text('Add Transaction'),
          ),
        ),
      ),
    );
  }
}
