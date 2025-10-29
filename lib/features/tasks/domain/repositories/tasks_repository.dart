import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

abstract class TasksRepository {
  Future<Task> createTask(Task task);
  Future<Task> getTaskDetails(int taskId);
  Future<List<Task>> getAllTasks();
  Future<Task> updateTask(int taskId, Task task);
  Future<void> deleteTask(int taskId);
}
