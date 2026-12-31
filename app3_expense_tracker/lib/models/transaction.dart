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

  Map<String, dynamic> toJson() => {
    'title': title,
    'amount': amount,
    'category': category,
    'date': date.toIso8601String(),
    'isExpense': isExpense,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    title: json['title'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    date: DateTime.parse(json['date'] as String),
    isExpense: json['isExpense'] as bool,
  );
}
