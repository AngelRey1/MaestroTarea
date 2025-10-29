import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class DeleteTask {
  
  DeleteTask(this.repository);
  final TasksRepository repository;
  
  Future<void> call(int taskId) async {
    return repository.deleteTask(taskId);
  }
}
