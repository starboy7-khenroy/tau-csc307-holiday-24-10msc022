import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

class CategoryBars extends StatelessWidget {
  const CategoryBars({super.key, required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    // Add up the expenses in each category.
    final totals = <String, double>{};
    for (final item in transactions.where((item) => item.isExpense)) {
      totals[item.category] = (totals[item.category] ?? 0) + item.amount;
    }
    if (totals.isEmpty) return const SizedBox.shrink();

    final spent = totals.values.fold(0.0, (sum, amount) => sum + amount);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Spending by category',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final entry in totals.entries) ...[
              const SizedBox(height: 12),
              Text(
                '${entry.key}: ${naira(entry.value)} '
                '(${(entry.value / spent * 100).round()}%)',
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: entry.value / spent,
                minHeight: 8,
                color: lime,
                backgroundColor: navyBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
