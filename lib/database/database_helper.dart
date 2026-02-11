import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tasks.dart';
import '../models/subtasks.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Create tasks table
    await db.execute('''
      CREATE TABLE tasks (
        id $idType,
        title $textType
      )
    ''');

    // Create subtasks table
    await db.execute('''
      CREATE TABLE subtasks (
        id $idType,
        taskId $integerType,
        title $textType,
        isCompleted $integerType,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');
  }

  // Create a new task
  Future<Task> createTask(Task task) async {
    final db = await instance.database;
    
    // Insert task
    final taskId = await db.insert('tasks', task.toMap());
    task.id = taskId;

    // Insert subtasks
    for (var subtask in task.subtasks) {
      subtask.taskId = taskId;
      final subtaskId = await db.insert('subtasks', subtask.toMap());
      subtask.id = subtaskId;
    }

    return task;
  }

  // Read all tasks
  Future<List<Task>> readAllTasks() async {
    final db = await instance.database;

    // Get all tasks
    final tasksResult = await db.query('tasks', orderBy: 'id ASC');
    List<Task> tasks = tasksResult.map((json) => Task.fromMap(json)).toList();

    // Get subtasks for each task
    for (var task in tasks) {
      final subtasksResult = await db.query(
        'subtasks',
        where: 'taskId = ?',
        whereArgs: [task.id],
      );
      task.subtasks = subtasksResult.map((json) => SubTask.fromMap(json)).toList();
    }

    return tasks;
  }

  // Update a task
  Future<int> updateTask(Task task) async {
    final db = await instance.database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Update a subtask
  Future<int> updateSubtask(SubTask subtask) async {
    final db = await instance.database;
    return db.update(
      'subtasks',
      subtask.toMap(),
      where: 'id = ?',
      whereArgs: [subtask.id],
    );
  }

  // Delete a task and its subtasks
  Future<int> deleteTask(int id) async {
    final db = await instance.database;
    
    // Delete subtasks first
    await db.delete(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [id],
    );

    // Delete task
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a specific subtask
  Future<int> deleteSubtask(int id) async {
    final db = await instance.database;
    return await db.delete(
      'subtasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Create a new subtask
  Future<SubTask> createSubtask(SubTask subtask) async {
    final db = await instance.database;
    final subtaskId = await db.insert('subtasks', subtask.toMap());
    subtask.id = subtaskId;
    return subtask;
  }

  // Get subtasks for a specific task
  Future<List<SubTask>> getSubtasksForTask(int taskId) async {
    final db = await instance.database;
    final result = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [taskId],
    );
    return result.map((json) => SubTask.fromMap(json)).toList();
  }

  // Close database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}