import 'package:flutter/material.dart';
import '../models/tasks.dart';
import '../models/subtasks.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({Key? key}) : super(key: key);

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _taskTitleController = TextEditingController();
  final List<TextEditingController> _subtaskControllers = [];

  @override
  void initState() {
    super.initState();
    // Start with one empty subtask field
    _addSubtaskField();
  }

  @override
  void dispose() {
    _taskTitleController.dispose();
    for (var controller in _subtaskControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addSubtaskField() {
    setState(() {
      _subtaskControllers.add(TextEditingController());
    });
  }

  void _removeSubtaskField(int index) {
    setState(() {
      _subtaskControllers[index].dispose();
      _subtaskControllers.removeAt(index);
    });
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      // Create subtasks from non-empty fields
      List<SubTask> subtasks = _subtaskControllers
          .where((controller) => controller.text.trim().isNotEmpty)
          .map((controller) => SubTask(title: controller.text.trim()))
          .toList();

      // Create the task
      Task newTask = Task(
        title: _taskTitleController.text.trim(),
        subtasks: subtasks,
      );

      // Return to previous page with the new task
      Navigator.pop(context, newTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveTask,
            tooltip: 'Save Task',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Task title field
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

            // Subtasks section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addSubtaskField,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Subtask'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Subtask fields
            ..._subtaskControllers.asMap().entries.map((entry) {
              int index = entry.key;
              TextEditingController controller = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Subtask ${index + 1}',
                          hintText: 'Enter subtask name',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.subdirectory_arrow_right),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.red),
                      onPressed: _subtaskControllers.length > 1
                          ? () => _removeSubtaskField(index)
                          : null,
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _saveTask,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text(
                'Save Task',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}