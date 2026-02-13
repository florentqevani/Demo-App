import 'package:flutter/material.dart';
import '../models/tasks.dart';
import '../models/subtasks.dart';
import '../database/database_helper.dart';

class EditTaskPage extends StatefulWidget {
  final Task task;

  const EditTaskPage({Key? key, required this.task}) : super(key: key);

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _taskTitleController;
  final List<SubtaskEdit> _subtasks = [];

  @override
  void initState() {
    super.initState();
    _taskTitleController = TextEditingController(text: widget.task.title);

    //Load existing subtasks
    for (var subtask in widget.task.subtasks) {
      _subtasks.add(
        SubtaskEdit(
          id: subtask.id,
          controller: TextEditingController(text: subtask.title),
          isCompleted: subtask.isCompleted,
          isExisting: true,
        ),
      );
    }

    //Add one empty field if no subtasks
    if (_subtasks.isEmpty) {
      _addSubtaskField();
    }
  }

  @override
  void dispose() {
    _taskTitleController.dispose();
    for (var subtask in _subtasks) {
      subtask.controller.dispose();
    }
    super.dispose();
  }

  void _addSubtaskField() {
    setState(() {
      _subtasks.add(
        SubtaskEdit(
          controller: TextEditingController(),
          isCompleted: false,
          isExisting: false,
        ),
      );
    });
  }

  void _removeSubtaskField(int index) {
    setState(() {
      _subtasks[index].controller.dispose();
      _subtasks[index].markedForDeletion = true;
    });
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      //Update task title
      widget.task.title = _taskTitleController.text.trim();
      await DatabaseHelper.instance.updateTask(widget.task);

      //Process subtasks
      List<SubTask> updatedSubtasks = [];

      for (var subtaskEdit in _subtasks) {
        if (subtaskEdit.markedForDeletion && subtaskEdit.id != null) {
          //Delete existing subtask from database
          await DatabaseHelper.instance.deleteSubtask(subtaskEdit.id!);
        } else if (!subtaskEdit.markedForDeletion &&
            subtaskEdit.controller.text.trim().isNotEmpty) {
          if (subtaskEdit.isExisting && subtaskEdit.id != null) {
            //Update existing subtask
            SubTask subtask = SubTask(
              id: subtaskEdit.id,
              taskId: widget.task.id,
              title: subtaskEdit.controller.text.trim(),
              isCompleted: subtaskEdit.isCompleted,
            );
            await DatabaseHelper.instance.updateSubtask(subtask);
            updatedSubtasks.add(subtask);
          } else {
            //Create new subtask
            SubTask newSubtask = SubTask(
              taskId: widget.task.id,
              title: subtaskEdit.controller.text.trim(),
              isCompleted: false,
            );
            SubTask createdSubtask = await DatabaseHelper.instance
                .createSubtask(newSubtask);
            updatedSubtasks.add(createdSubtask);
          }
        }
      }

      //Update task's subtasks list
      widget.task.subtasks = updatedSubtasks;

      //Return updated task to previous page
      if (mounted) {
        Navigator.pop(context, widget.task);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    //Filter out deleted subtasks for display
    final visibleSubtasks = _subtasks
        .where((s) => !s.markedForDeletion)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveTask,
            tooltip: 'Save Changes',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            //Task title field
            TextFormField(
              controller: _taskTitleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                hintText: 'Enter task name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.task),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 24),

            //Subtasks section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtasks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _addSubtaskField,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Subtask'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            //Subtask fields
            ...visibleSubtasks.asMap().entries.map((entry) {
              int displayIndex = entry.key;
              int actualIndex = _subtasks.indexOf(entry.value);
              SubtaskEdit subtaskEdit = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    //Checkbox for existing subtasks
                    if (subtaskEdit.isExisting)
                      Checkbox(
                        value: subtaskEdit.isCompleted,
                        onChanged: (value) {
                          setState(() {
                            subtaskEdit.isCompleted = value ?? false;
                          });
                        },
                      ),
                    Expanded(
                      child: TextFormField(
                        controller: subtaskEdit.controller,
                        decoration: InputDecoration(
                          labelText: 'Subtask ${displayIndex + 1}',
                          hintText: 'Enter subtask name',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(
                            Icons.subdirectory_arrow_right,
                          ),
                        ),
                        style: TextStyle(
                          decoration: subtaskEdit.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: subtaskEdit.isCompleted
                              ? Colors.grey
                              : Colors.black,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                      ),
                      onPressed: visibleSubtasks.length > 1
                          ? () => _removeSubtaskField(actualIndex)
                          : null,
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 24),

            //Save button
            ElevatedButton(
              onPressed: _saveTask,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Save Changes', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

//Helper class to track subtask editing state
class SubtaskEdit {
  int? id;
  TextEditingController controller;
  bool isCompleted;
  bool isExisting;
  bool markedForDeletion;

  SubtaskEdit({
    this.id,
    required this.controller,
    required this.isCompleted,
    required this.isExisting,
    this.markedForDeletion = false,
  });
}
