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

  bool get hasChanges =>
      titleInput.text != (widget.note?.title ?? '') ||
      courseInput.text != (widget.note?.course ?? '') ||
      bodyInput.text != (widget.note?.body ?? '') ||
      due != widget.note?.due;

  @override
  void dispose() {
    titleInput.dispose();
    courseInput.dispose();
    bodyInput.dispose();
    super.dispose();
  }

  Future<void> pickDeadline() async {
    final start = due ?? DateTime(2027, 1, 1, 23, 59);
    final day = await showDatePicker(
      context: context,
      initialDate: due ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (!mounted) return;
    final chosen = time ?? TimeOfDay.fromDateTime(start);
    setState(() {
      due = DateTime(day.year, day.month, day.day, chosen.hour, chosen.minute);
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
                    OutlinedButton.icon(
                      onPressed: pickDeadline,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: Theme.of(context)
                            .colorScheme
                            .onSurface,
                      ),
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        date == null
                            ? 'Add Deadline'
                            : 'Deadline: ${date.day}/${date.month}/${date.year}, ${clock(date)}',
                      ),
                    ),
                    if (date != null)
                      TextButton(
                        onPressed: () => setState(() => due = null),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface,
                        ),
                        child: const Text('Remove Deadline'),
                      ),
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
