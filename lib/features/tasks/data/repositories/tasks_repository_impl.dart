import 'package:smart_task_manager/core/network/network_exceptions.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_local_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';

class TasksRepositoryImpl implements TasksRepository {
  
  TasksRepositoryImpl(this._remoteDataSource, this._localDataSource);
  final TasksRemoteDataSource _remoteDataSource;
  final TasksLocalDataSource _localDataSource;
  
  @override
  Future<Task> createTask(Task task) async {
    try {
      final taskModel = await _remoteDataSource.createTask(
        TaskModel(
          title: task.title,
          description: task.description,
          completed: task.completed,
          userId: task.userId,
        ),
      );
      
      // Cache the created task
      await _localDataSource.cacheTask(taskModel);
      
      return Task(
        id: taskModel.id,
        title: taskModel.title,
        description: taskModel.description,
        completed: taskModel.completed,
        userId: taskModel.userId,
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to create task: $e');
    }
  }
  
  @override
  Future<Task> getTaskDetails(int taskId) async {
    try {
      final taskModel = await _remoteDataSource.getTaskDetails(taskId);
      
      // Cache the fetched task
      await _localDataSource.cacheTask(taskModel);
      
      return Task(
        id: taskModel.id,
        title: taskModel.title,
        description: taskModel.description,
        completed: taskModel.completed,
        userId: taskModel.userId,
      );
    } on NetworkException {
      // Try to get from cache if network fails
      final cachedTask = _localDataSource.getTask(taskId);
      if (cachedTask != null) {
        return Task(
          id: cachedTask.id,
          title: cachedTask.title,
          description: cachedTask.description,
          completed: cachedTask.completed,
          userId: cachedTask.userId,
        );
      }
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to fetch task: $e');
    }
  }
  
  @override
  Future<List<Task>> getAllTasks() async {
    try {
      final taskModels = await _remoteDataSource.getAllTasks();
      
      // Cache all fetched tasks
      await _localDataSource.cacheTasks(taskModels);
      
      return taskModels
          .map((model) => Task(
                id: model.id,
                title: model.title,
                description: model.description,
                completed: model.completed,
                userId: model.userId,
              ))
          .toList();
    } on NetworkException {
      // Return cached tasks if network fails
      final cachedTasks = _localDataSource.getAllTasks();
      if (cachedTasks.isNotEmpty) {
        return cachedTasks
            .map((model) => Task(
                  id: model.id,
                  title: model.title,
                  description: model.description,
                  completed: model.completed,
                  userId: model.userId,
                ))
            .toList();
      }
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to fetch tasks: $e');
    }
  }
  
  // Get tasks from local cache only (no network call)
  Future<List<Task>> getCachedTasks() async {
    final cachedTasks = _localDataSource.getAllTasks();
    return cachedTasks
        .map((model) => Task(
              id: model.id,
              title: model.title,
              description: model.description,
              completed: model.completed,
              userId: model.userId,
            ))
        .toList();
  }
  
  // Get tasks with pagination
  Future<List<Task>> getTasksPaginated(int page, int limit) async {
    try {
      final taskModels = await _remoteDataSource.getTasksPaginated(page, limit);
      
      // Cache the fetched tasks for offline access
      await _localDataSource.cacheTasks(taskModels);
      
      // Return server data directly (JSONPlaceholder behavior)
      return taskModels
          .map((model) => Task(
                id: model.id,
                title: model.title,
                description: model.description,
                completed: model.completed,
                userId: model.userId,
              ))
          .toList();
    } on NetworkException {
      // Return cached tasks if network fails
      final cachedTasks = _localDataSource.getAllTasks();
      return cachedTasks
          .map((model) => Task(
                id: model.id,
                title: model.title,
                description: model.description,
                completed: model.completed,
                userId: model.userId,
              ))
          .toList();
    } catch (e) {
      throw NetworkException('Failed to fetch tasks: $e');
    }
  }
  
  @override
  Future<Task> updateTask(int taskId, Task task) async {
    try {
      final taskModel = await _remoteDataSource.updateTask(
        taskId,
        TaskModel(
          id: taskId,
          title: task.title,
          description: task.description,
          completed: task.completed,
          userId: task.userId,
        ),
      );
      
      // Update cache
      await _localDataSource.cacheTask(taskModel);
      
      return Task(
        id: taskModel.id,
        title: taskModel.title,
        description: taskModel.description,
        completed: taskModel.completed,
        userId: taskModel.userId,
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to update task: $e');
    }
  }
  
  @override
  Future<void> deleteTask(int taskId) async {
    try {
      await _remoteDataSource.deleteTask(taskId);
      
      // Delete from cache
      await _localDataSource.deleteTask(taskId);
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to delete task: $e');
    }
  }
}
