// Shows a time like 11:59 PM.
String clock(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final period = value.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

// Turns a deadline into short words.
String dueLabel(
  DateTime due, {
  required bool isDone,
  required bool hasTime,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    due.year,
    due.month,
    due.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  final date = '${due.day}/${due.month}/${due.year}';
  final time = hasTime ? ', ${clock(due)}' : '';

  if (isDone) return 'Due $date$time';
  if (days < 0 || (hasTime && due.isBefore(today))) {
    return 'Overdue: $date$time';
  }
  if (days == 0) return 'Due today$time';
  if (days == 1) return 'Due tomorrow$time';
  return 'Due $date$time';
}
