import 'task_type.dart';
//  An academic task.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.type,
    this.dueDate,
    this.completed = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as int,
        title: json['title'] as String,
        type: TaskType.values.byName(json['type'] as String),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        completed: json['completed'] as bool? ?? false,
      );

  final int id;
  final String title;
  final TaskType type;
  final DateTime? dueDate;
  final bool completed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type.name,
        'dueDate': dueDate?.toIso8601String(),
        'completed': completed,
      };

  Task copyWith({
    int? id,
    String? title,
    TaskType? type,
    DateTime? dueDate,
    bool? completed,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        type: type ?? this.type,
        dueDate: dueDate ?? this.dueDate,
        completed: completed ?? this.completed,
      );
}
