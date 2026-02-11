import 'subtasks.dart';

class Task {
  int? id;  // Database ID
  String title;
  List<SubTask> subtasks;
  bool isExpanded;

  Task({
    this.id,
    required this.title,
    required this.subtasks,
    this.isExpanded = false,
  });

  // Calculate completion percentage
  double get progress {
    if (subtasks.isEmpty) return 0.0;
    int completed = subtasks.where((st) => st.isCompleted).length;
    return completed / subtasks.length;
  }

  bool get isFullyCompleted => subtasks.every((st) => st.isCompleted);

  // Convert Task to Map for database (without subtasks)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
    };
  }

  // Create Task from Map (without subtasks)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      subtasks: [],
    );
  }
}