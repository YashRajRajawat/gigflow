import 'package:firebase_core/firebase_core.dart';

import '../../../../core/errors/task_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';
import '../datasources/task_error_mapper.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;

  const TaskRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<TaskEntity>> watchTasks(String userId) async* {
    try {
      yield* remoteDataSource.watchTasks(userId);
    } on FirebaseException catch (e) {
      throw TaskErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const TaskException('Unable to retrieve tasks.');
    }
  }

  @override
  Future<void> createTask(String userId, TaskEntity task) async {
    try {
      await remoteDataSource.createTask(userId, TaskModel.fromEntity(task));
    } on FirebaseException catch (e) {
      throw TaskErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const TaskException('Unable to create task.');
    }
  }

  @override
  Future<void> updateTask(String userId, TaskEntity task) async {
    try {
      await remoteDataSource.updateTask(userId, TaskModel.fromEntity(task));
    } on FirebaseException catch (e) {
      throw TaskErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const TaskException('Unable to update task.');
    }
  }

  @override
  Future<void> deleteTask(String userId, String taskId) async {
    try {
      await remoteDataSource.deleteTask(userId, taskId);
    } on FirebaseException catch (e) {
      throw TaskErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const TaskException('Unable to delete task.');
    }
  }

  @override
  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) async {
    try {
      await remoteDataSource.toggleTaskCompletion(userId, taskId, isCompleted);
    } on FirebaseException catch (e) {
      throw TaskErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const TaskException('Unable to update task status.');
    }
  }
}
