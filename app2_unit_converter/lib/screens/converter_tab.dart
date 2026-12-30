import 'package:material_ui/material_ui.dart';

import '../logic/converter.dart';
import '../theme/app_theme.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  final input = TextEditingController();
  Category category = Category.temperature;
  String from = '°C';
  String to = '°F';

  // Keeps what you typed when you switch tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  String? validate(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter a number';
    final value = double.tryParse(text.trim());
    if (value == null || !value.isFinite) return 'Use numbers only';
    if (value < 0 && category != Category.temperature) {
      return 'Value cannot be negative';
    }
    return null;
  }

  String get result {
    if (validate(input.text) != null) return '–';
    final answer = convert(double.parse(input.text.trim()), from, to);
    final short = answer.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
    return '$short $to';
  }

  Widget unitPicker(String label, String value, ValueChanged<String> onPick) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final unit in units[category]!)
              DropdownMenuItem(value: unit, child: Text(unit)),
          ],
          onChanged: (unit) => setState(() => onPick(unit!)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<Category>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: Category.temperature,
                    label: Text('Temp'),
                  ),
                  ButtonSegment(value: Category.length, label: Text('Length')),
                  ButtonSegment(value: Category.weight, label: Text('Weight')),
                ],
                selected: {category},
                onSelectionChanged: (picked) => setState(() {
                  category = picked.first;
                  from = units[category]![0];
                  to = units[category]![1];
                  input.clear();
                }),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: cobalt,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    result,
                    style: const TextStyle(color: Colors.white, fontSize: 40),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: input,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Value',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              unitPicker('From', from, (unit) => from = unit),
              const SizedBox(height: 16),
              unitPicker('To', to, (unit) => to = unit),
            ],
          ),
        ),
      ),
    );
  }
}
