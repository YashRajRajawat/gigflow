import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import 'task_providers.dart';

enum TaskWriteResult { synced, pending }

final taskControllerProvider = Provider<TaskController>((ref) {
  return TaskController(
    ref.watch(createTaskUseCaseProvider).call,
    ref.watch(updateTaskUseCaseProvider).call,
    ref.watch(deleteTaskUseCaseProvider).call,
    ref.watch(toggleTaskCompletionUseCaseProvider).call,
  );
});

class TaskController {
  final Future<void> Function(String, TaskEntity) _createTask;
  final Future<void> Function(String, TaskEntity) _updateTask;
  final Future<void> Function(String, String) _deleteTask;
  final Future<void> Function(String, String, bool) _toggleTask;

  const TaskController(
    this._createTask,
    this._updateTask,
    this._deleteTask,
    this._toggleTask,
  );

  Future<TaskWriteResult> _execute(Future<void> operation) async {
    try {
      await operation.timeout(const Duration(seconds: 4));

      return TaskWriteResult.synced;
    } on TimeoutException {
      return TaskWriteResult.pending;
    }
  }

  Future<TaskWriteResult> createTask(String userId, TaskEntity task) {
    return _execute(_createTask(userId, task));
  }

  Future<TaskWriteResult> updateTask(String userId, TaskEntity task) {
    return _execute(_updateTask(userId, task));
  }

  Future<TaskWriteResult> deleteTask(String userId, String taskId) {
    return _execute(_deleteTask(userId, taskId));
  }

  Future<TaskWriteResult> toggleCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) {
    return _execute(_toggleTask(userId, taskId, isCompleted));
  }
}
