import 'package:material_ui/material_ui.dart';

import '../logic/due.dart';
import '../models/note.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.note});

  // Null means we are writing a new note.
  final Note? note;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final formKey = GlobalKey<FormState>();
  late final titleInput = TextEditingController(text: widget.note?.title);
  late final courseInput = TextEditingController(text: widget.note?.course);
  late final bodyInput = TextEditingController(text: widget.note?.body);
  late DateTime? due = widget.note?.due;
  late bool hasTime = widget.note?.hasTime ?? false;

  bool get hasChanges =>
      titleInput.text != (widget.note?.title ?? '') ||
      courseInput.text != (widget.note?.course ?? '') ||
      bodyInput.text != (widget.note?.body ?? '') ||
      due != widget.note?.due ||
      hasTime != (widget.note?.hasTime ?? false);

  @override
  void dispose() {
    titleInput.dispose();
    courseInput.dispose();
    bodyInput.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final day = await showDatePicker(
      context: context,
      initialDate: due ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (day == null || !mounted) return;
    setState(() {
      due = DateTime(
        day.year,
        day.month,
        day.day,
        due?.hour ?? 0,
        due?.minute ?? 0,
      );
    });
  }

  Future<void> pickTime() async {
    final date = due!;
    final time = await showTimePicker(
      context: context,
      initialTime: hasTime
          ? TimeOfDay.fromDateTime(date)
          : const TimeOfDay(hour: 23, minute: 59),
    );
    if (time == null || !mounted) return;
    setState(() {
      due = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      hasTime = true;
    });
  }

  void removeTime() {
    setState(() {
      due = DateTime(due!.year, due!.month, due!.day);
      hasTime = false;
    });
  }

  void save() {
    // Stops a quick double tap from saving twice.
    if (!ModalRoute.of(context)!.isCurrent) return;
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Note(
        title: titleInput.text.trim(),
        body: bodyInput.text.trim(),
        updatedAt: DateTime.now(),
        course: courseInput.text.trim().toUpperCase(),
        due: due,
        hasTime: hasTime,
        isDone: widget.note?.isDone ?? false,
        isPinned: widget.note?.isPinned ?? false,
      ),
    );
  }

  Future<void> confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('What you wrote is not saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Writing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  Widget deadlineButton(IconData icon, String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        icon: Icon(icon),
        label: Text(text),
      ),
    );
  }

  Widget removeButton(String text, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      child: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = due;

    return PopScope(
      canPop: !hasChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
        ),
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
                    TextFormField(
                      controller: titleInput,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (text) => text == null || text.trim().isEmpty
                          ? 'Enter a title'
                          : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: courseInput,
                      maxLength: 12,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Course code (optional)',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: bodyInput,
                      minLines: 6,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Note',
                        alignLabelWithHint: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    deadlineButton(
                      Icons.event_outlined,
                      date == null
                          ? 'Add Deadline'
                          : 'Date: ${date.day}/${date.month}/${date.year}',
                      pickDate,
                    ),
                    if (date != null) ...[
                      deadlineButton(
                        Icons.schedule,
                        hasTime
                            ? 'Time: ${clock(date)}'
                            : 'Add Time (optional)',
                        pickTime,
                      ),
                      if (hasTime) removeButton('Remove Time', removeTime),
                      removeButton(
                        'Remove Deadline',
                        () => setState(() {
                          due = null;
                          hasTime = false;
                        }),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: save,
                      child: const Text('Save Note'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
