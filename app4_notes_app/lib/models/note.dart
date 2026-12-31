class Note {
  const Note({
    required this.title,
    required this.body,
    required this.updatedAt,
    this.course = '',
    this.due,
    this.isDone = false,
    this.isPinned = false,
  });

  final String title;
  final String body;
  final DateTime updatedAt;
  final String course;
  final DateTime? due;
  final bool isDone;
  final bool isPinned;

  // Makes a copy with the tick or pin changed.
  Note copyWith({bool? isDone, bool? isPinned}) => Note(
    title: title,
    body: body,
    updatedAt: updatedAt,
    course: course,
    due: due,
    isDone: isDone ?? this.isDone,
    isPinned: isPinned ?? this.isPinned,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'course': course,
    'due': due?.toIso8601String(),
    'isDone': isDone,
    'isPinned': isPinned,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    course: json['course'] as String,
    due: json['due'] == null ? null : DateTime.parse(json['due'] as String),
    isDone: json['isDone'] as bool,
    isPinned: json['isPinned'] as bool,
  );
}
