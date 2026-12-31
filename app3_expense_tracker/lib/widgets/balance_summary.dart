import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../theme/app_theme.dart';

class BalanceSummary extends StatelessWidget {
  const BalanceSummary({
    super.key,
    required this.income,
    required this.expenses,
  });

  final double income;
  final double expenses;

  // Null means there is nothing to warn about.
  String? get warning {
    final balance = income - expenses;
    if (balance < 0) return 'You have spent more than you received.';
    if (income > 0 && balance < income * 0.2) {
      return 'Low money: less than 20% of your income is left.';
    }
    return null;
  }

  Widget _amount(String label, double value, double size) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            naira(value),
            style: TextStyle(color: Colors.white, fontSize: size),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = warning;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cobalt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _amount('Balance', income - expenses, 40),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _amount('Income', income, 20)),
              const SizedBox(width: 12),
              Expanded(child: _amount('Expenses', expenses, 20)),
            ],
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: lime,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: charcoal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
