import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';

class TasksRemoteDataSource {
  
  TasksRemoteDataSource(this._dioClient);
  final DioClient _dioClient;
  
  // POST: Create a new task
  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _dioClient.post(
      '/posts', // JSONPlaceholder endpoint
      data: task.toJson(),
    );
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }
  
  // GET: Fetch task details
  Future<TaskModel> getTaskDetails(int taskId) async {
    final response = await _dioClient.get('/posts/$taskId');
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }
  
  // GET: Fetch all tasks
  Future<List<TaskModel>> getAllTasks() async {
    final response = await _dioClient.get('/posts');
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
  
  // GET: Fetch tasks with pagination
  Future<List<TaskModel>> getTasksPaginated(int page, int limit) async {
    final response = await _dioClient.get(
      '/posts',
      queryParams: {
        '_page': page,
        '_limit': limit,
      },
    );
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
  
  // PUT: Update a task
  Future<TaskModel> updateTask(int taskId, TaskModel task) async {
    final response = await _dioClient.put(
      '/posts/$taskId',
      data: task.toJson(),
    );
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }
  
  // DELETE: Delete a task
  Future<void> deleteTask(int taskId) async {
    await _dioClient.delete('/posts/$taskId');
  }
}
