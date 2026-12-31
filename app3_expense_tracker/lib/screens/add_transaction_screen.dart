import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final formKey = GlobalKey<FormState>();
  final titleInput = TextEditingController();
  final amountInput = TextEditingController();
  bool isExpense = true;
  String category = 'Food';
  DateTime date = DateTime.now();

  List<String> get categories => isExpense
      ? ['Food', 'Transport', 'Data', 'Other']
      : ['Allowance', 'Gift', 'Other'];

  @override
  void dispose() {
    titleInput.dispose();
    amountInput.dispose();
    super.dispose();
  }

  String? validateTitle(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter a title';
    return null;
  }

  String? validateAmount(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter an amount';
    final value = double.tryParse(text.trim());
    if (value == null) return 'Use numbers only, without commas';
    if (!(value > 0 && value <= 1000000000)) {
      return 'Enter above 0, up to 1000000000';
    }
    return null;
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => date = picked);
  }

  void save() {
    // Stops a quick double tap from saving twice.
    if (!ModalRoute.of(context)!.isCurrent) return;
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Transaction(
        title: titleInput.text.trim(),
        amount: double.parse(amountInput.text.trim()),
        category: category,
        date: date,
        isExpense: isExpense,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('Expense')),
                      ButtonSegment(value: false, label: Text('Income')),
                    ],
                    selected: {isExpense},
                    onSelectionChanged: (picked) => setState(() {
                      isExpense = picked.first;
                      category = categories.first;
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: titleInput,
                    validator: validateTitle,
                    maxLength: 40,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: amountInput,
                    validator: validateAmount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (\u20A6)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    // A new key refreshes the list when the type changes.
                    key: ValueKey(isExpense),
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final name in categories)
                        DropdownMenuItem(value: name, child: Text(name)),
                    ],
                    onChanged: (name) => setState(() => category = name!),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: pickDate,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                    ),
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('Date: ${date.day}/${date.month}/${date.year}'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: save,
                    child: const Text('Save Transaction'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
