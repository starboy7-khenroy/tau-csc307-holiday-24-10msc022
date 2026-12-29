import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/student.dart';
import 'id_card.dart';

class IdSection extends StatefulWidget {
  const IdSection({super.key});

  @override
  State<IdSection> createState() => _IdSectionState();
}

class _IdSectionState extends State<IdSection> {
  bool showQr = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        AnimatedSwitcher(
          duration: Duration(milliseconds: reduceMotion ? 0 : 250),
          child: showQr
              ? _qrCard(context)
              : const IdCard(key: ValueKey('card')),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => setState(() => showQr = !showQr),
          icon: Icon(showQr ? Icons.badge_outlined : Icons.qr_code),
          label: Text(showQr ? 'Show ID Card' : 'Show QR Code'),
        ),
      ],
    );
  }

  Widget _qrCard(BuildContext context) {
    final details = [
      student.fullName,
      student.matricNumber,
      student.department,
      student.level,
      student.email,
      student.phone,
      'GitHub: ${student.github}',
    ].join('\n');

    return Card.outlined(
      key: const ValueKey('qr'),
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: QrImageView(
          data: details,
          size: 220,
          backgroundColor: Colors.white,
          semanticsLabel: 'QR code with student details',
        ),
      ),
    );
  }
}
