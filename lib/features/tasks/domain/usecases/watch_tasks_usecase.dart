import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class WatchTasksUseCase {
  final TaskRepository repository;

  const WatchTasksUseCase(this.repository);

  Stream<List<TaskEntity>> call(String userId) {
    return repository.watchTasks(userId);
  }
}
