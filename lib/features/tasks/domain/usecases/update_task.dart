import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class UpdateTask {
  
  UpdateTask(this.repository);
  final TasksRepository repository;
  
  Future<Task> call(int taskId, String title, String description, bool completed) async {
    final task = Task(
      id: taskId,
      title: title,
      description: description,
      completed: completed,
    );
    
    return repository.updateTask(taskId, task);
  }
}
