class Transaction {
  const Transaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isExpense,
  });

  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isExpense;
}
