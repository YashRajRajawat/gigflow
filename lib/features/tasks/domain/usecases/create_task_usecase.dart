import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class CreateTaskUseCase {
  final TaskRepository repository;

  const CreateTaskUseCase(this.repository);

  Future<void> call(String userId, TaskEntity task) {
    return repository.createTask(userId, task);
  }
}
