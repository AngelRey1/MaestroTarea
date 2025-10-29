import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class GetTaskDetails {
  
  GetTaskDetails(this.repository);
  final TasksRepository repository;
  
  Future<Task> call(int taskId) async {
    return repository.getTaskDetails(taskId);
  }
}
