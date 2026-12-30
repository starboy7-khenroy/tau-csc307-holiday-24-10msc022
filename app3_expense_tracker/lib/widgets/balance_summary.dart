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
        ],
      ),
    );
  }
}
