import 'package:flutter/material.dart';
import '../models/tasks.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final int taskIndex;
  final VoidCallback onToggleExpansion;
  final Future<void> Function(int) onToggleSubtask;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskCard({
    Key? key,
    required this.task,
    required this.taskIndex,
    required this.onToggleExpansion,
    required this.onToggleSubtask,
    required this.onDelete,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          // Main task header - clickable to expand/collapse
          InkWell(
            onTap: onToggleExpansion,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Expand/collapse icon
                  Icon(
                    task.isExpanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    size: 28,
                  ),
                  const SizedBox(width: 8),

                  // Task title and progress
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            decoration: task.isFullyCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: task.progress,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  task.isFullyCompleted
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${task.subtasks.where((st) => st.isCompleted).length}/${task.subtasks.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Edit button
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                    onPressed: onEdit,
                    tooltip: 'Edit Task',
                  ),

                  // Delete button
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                    tooltip: 'Delete Task',
                  ),
                ],
              ),
            ),
          ),

          // Subtasks - shown when expanded
          if (task.isExpanded)
            Container(
              color: Colors.grey[100],
              child: Column(
                children: task.subtasks.asMap().entries.map((entry) {
                  int subtaskIndex = entry.key;
                  var subtask = entry.value;

                  return CheckboxListTile(
                    contentPadding: const EdgeInsets.only(left: 56, right: 16),
                    title: Text(
                      subtask.title,
                      style: TextStyle(
                        decoration: subtask.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: subtask.isCompleted ? Colors.grey : Colors.black,
                      ),
                    ),
                    value: subtask.isCompleted,
                    onChanged: (bool? value) {
                      onToggleSubtask(subtaskIndex);
                    },
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}