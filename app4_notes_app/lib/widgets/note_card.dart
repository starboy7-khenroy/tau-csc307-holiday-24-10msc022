import 'package:material_ui/material_ui.dart';

import '../logic/courses.dart';
import '../logic/due.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onDone,
    required this.onPin,
    required this.onDelete,
  });

  final Note note;
  final VoidCallback onTap;
  final ValueChanged<bool?> onDone;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  String get edited {
    final value = note.updatedAt;
    final minute = value.minute.toString().padLeft(2, '0');
    return 'Edited ${value.day}/${value.month}/${value.year}, '
        '${value.hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final color = courseColor(note.course);
    final due = note.due;
    final label = due == null
        ? null
        : dueLabel(due, isDone: note.isDone, hasTime: note.hasTime);
    final isLate = label != null && label.startsWith('Overdue');
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
          icon: Icon(note.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
          onPressed: onPin,
        ),
        IconButton(
          tooltip: 'Delete note',
          icon: const Icon(Icons.delete_outline),
          color: Theme.of(context).colorScheme.error,
          onPressed: onDelete,
        ),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.only(left: 10, right: 4),
            onTap: onTap,
            leading: Checkbox(
              value: note.isDone,
              semanticLabel: 'Done',
              onChanged: onDone,
            ),
            title: Text(
              note.title,
              maxLines: bigText ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                decoration: note.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.course.isNotEmpty)
                  Text(
                    note.course,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                if (note.body.isNotEmpty)
                  Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (label != null)
                  Text(
                    label,
                    style: TextStyle(
                      color: isLate
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(edited),
                // Big text: the buttons move below, so words get more room.
                if (bigText) buttons,
              ],
            ),
            trailing: bigText ? null : buttons,
          ),
          if (note.course.isNotEmpty)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 6,
              child: ColoredBox(color: color),
            ),
        ],
      ),
    );
  }
}
