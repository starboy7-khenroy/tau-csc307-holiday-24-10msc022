class Note {
  const Note({
    required this.title,
    required this.body,
    required this.updatedAt,
    this.course = '',
    this.due,
    this.hasTime = false,
    this.isDone = false,
    this.isPinned = false,
  });

  final String title;
  final String body;
  final DateTime updatedAt;
  final String course;
  final DateTime? due;
  final bool hasTime;
  final bool isDone;
  final bool isPinned;

  // Makes a copy with the tick or pin changed.
  Note copyWith({bool? isDone, bool? isPinned}) => Note(
    title: title,
    body: body,
    updatedAt: updatedAt,
    course: course,
    due: due,
    hasTime: hasTime,
    isDone: isDone ?? this.isDone,
    isPinned: isPinned ?? this.isPinned,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'course': course,
    'due': due?.toIso8601String(),
    'hasTime': hasTime,
    'isDone': isDone,
    'isPinned': isPinned,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    course: json['course'] as String,
    due: json['due'] == null ? null : DateTime.parse(json['due'] as String),
    hasTime: json['hasTime'] as bool? ?? false,
    isDone: json['isDone'] as bool,
    isPinned: json['isPinned'] as bool,
  );
}
