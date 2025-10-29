import 'package:hive/hive.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';

class TasksLocalDataSource {
  TasksLocalDataSource(this._box);

  final Box<TaskModel> _box;

  static const String _boxName = 'tasks';

  static Future<TasksLocalDataSource> create() async {
    Box<TaskModel>? box;
    
    try {
      box = await Hive.openBox<TaskModel>(_boxName);
      return TasksLocalDataSource(box);
    } catch (e) {
      // If there's an error opening the box (e.g., corrupted data),
      // delete it and start fresh
      try {
        await box?.close();
      } catch (_) {}
      
      await Hive.deleteBoxFromDisk(_boxName);
      
      box = await Hive.openBox<TaskModel>(_boxName);
      return TasksLocalDataSource(box);
    }
  }

  // Get all cached tasks
  List<TaskModel> getAllTasks() {
    return _box.values.toList();
  }

  // Get a specific task by ID
  TaskModel? getTask(int id) {
    return _box.get(id);
  }

  // Cache a single task
  Future<void> cacheTask(TaskModel task) async {
    if (task.id != null) {
      await _box.put(task.id, task);
    }
  }

  // Cache multiple tasks (replaces existing cache with server data)
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final taskMap = <int, TaskModel>{};
    
    for (final task in tasks) {
      if (task.id != null) {
        taskMap[task.id!] = task;
      }
    }
    await _box.putAll(taskMap);
  }

  // Delete a task from cache
  Future<void> deleteTask(int id) async {
    await _box.delete(id);
  }

  // Clear all cached tasks
  Future<void> clearAll() async {
    await _box.clear();
  }

  // Check if cache is empty
  bool isEmpty() {
    return _box.isEmpty;
  }

  // Get cache size
  int get cacheSize => _box.length;
}
