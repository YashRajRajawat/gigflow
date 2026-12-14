import '../repositories/task_repository.dart';

class ToggleTaskCompletionUseCase {
  final TaskRepository repository;

  const ToggleTaskCompletionUseCase(this.repository);

  Future<void> call(String userId, String taskId, bool isCompleted) {
    return repository.toggleTaskCompletion(userId, taskId, isCompleted);
  }
}
