import '../entities/task_entity.dart';

abstract class TaskRepository {
  Stream<List<TaskEntity>> watchTasks(String userId);

  Future<void> createTask(String userId, TaskEntity task);

  Future<void> updateTask(String userId, TaskEntity task);

  Future<void> deleteTask(String userId, String taskId);

  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  );
}
