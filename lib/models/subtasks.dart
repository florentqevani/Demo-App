class SubTask {
  int? id;  // Database ID
  int? taskId;  // Foreign key to task
  String title;
  bool isCompleted;

  SubTask({
    this.id,
    this.taskId,
    required this.title,
    this.isCompleted = false,
  });

  // Convert SubTask to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  // Create SubTask from Map
  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'],
      taskId: map['taskId'],
      title: map['title'],
      isCompleted: map['isCompleted'] == 1,
    );
  }
}