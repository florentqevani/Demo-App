import 'package:flutter/material.dart';
import '../models/tasks.dart';
import '../widgets/task_card.dart';
import '../database/database_helper.dart';
import 'add_tasks.dart';
import 'edit_tasks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class TaskProgressPage extends StatefulWidget {
  const TaskProgressPage({Key? key}) : super(key: key);

  @override
  State<TaskProgressPage> createState() => _TaskProgressPageState();
}

class _TaskProgressPageState extends State<TaskProgressPage> {
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  //Load tasks from database
  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
    });

    final tasks = await DatabaseHelper.instance.readAllTasks();

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  //Calculate overall progress
  double get _overallProgress {
    if (_tasks.isEmpty) return 0.0;
    double totalProgress = _tasks.fold(0.0, (sum, task) => sum + task.progress);
    return totalProgress / _tasks.length;
  }

  //Navigate to add task page
  void _navigateToAddTask() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskPage()),
    );

    //Add the new task if returned
    if (result != null && result is Task) {
      final createdTask = await DatabaseHelper.instance.createTask(result);
      setState(() {
        _tasks.add(createdTask);
      });
    }
  }

  //Navigate to edit task page
  void _navigateToEditTask(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskPage(task: _tasks[index]),
      ),
    );

    //Update the task if changes were made
    if (result != null && result is Task) {
      setState(() {
        _tasks[index] = result;
      });
    }
  }

  //Delete a task
  Future<void> _deleteTask(int index) async {
    final taskId = _tasks[index].id;
    if (taskId != null) {
      await DatabaseHelper.instance.deleteTask(taskId);
      setState(() {
        _tasks.removeAt(index);
      });
    }
  }

  //Task expansion
  void _toggleTaskExpansion(int index) {
    setState(() {
      _tasks[index].isExpanded = !_tasks[index].isExpanded;
    });
  }

  //Subtask completion
  Future<void> _toggleSubtask(int taskIndex, int subtaskIndex) async {
    final subtask = _tasks[taskIndex].subtasks[subtaskIndex];
    subtask.isCompleted = !subtask.isCompleted;

    //Update in database
    await DatabaseHelper.instance.updateSubtask(subtask);

    setState(() {
      //UI update
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Progress Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddTask,
            tooltip: 'Add Task',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                //Crashlytics
                ElevatedButton(
                  onPressed: () {
                    FirebaseCrashlytics.instance.crash(); // Forces a crash
                  },
                  child: Text('Test Crash'),
                ),
                //Overall progress section
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Overall Progress',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${(_overallProgress * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _overallProgress,
                        minHeight: 12,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),

                //Task list
                Expanded(
                  child: _tasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No tasks yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: _navigateToAddTask,
                                icon: const Icon(Icons.add),
                                label: const Text('Add Your First Task'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            return TaskCard(
                              task: _tasks[index],
                              taskIndex: index,
                              onToggleExpansion: () =>
                                  _toggleTaskExpansion(index),
                              onToggleSubtask: (subtaskIndex) =>
                                  _toggleSubtask(index, subtaskIndex),
                              onDelete: () => _showDeleteDialog(index),
                              onEdit: () => _navigateToEditTask(index),
                            );
                          },
                        ),
                ),
              ],
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        child: const Icon(Icons.add),
        tooltip: 'Add Task',
      ),
    );
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${_tasks[index].title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _deleteTask(index);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
