import 'subtasks.dart';

class Task {
  String title;
  List<SubTask> subtasks;
  bool isExpanded;

  Task({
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
}