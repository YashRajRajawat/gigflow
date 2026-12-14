import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

class TaskRemoteDataSource {
  final FirebaseFirestore firestore;

  const TaskRemoteDataSource(this.firestore);

  CollectionReference<Map<String, dynamic>> _tasks(String userId) {
    return firestore.collection('users').doc(userId).collection('tasks');
  }

  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasks(userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TaskModel.fromFirestore).toList());
  }

  Future<void> createTask(String userId, TaskModel task) async {
    await _tasks(userId).add(task.toFirestore());
  }

  Future<void> updateTask(String userId, TaskModel task) async {
    await _tasks(userId).doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'dueDate': Timestamp.fromDate(task.dueDate),
      'priority': task.priority.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTask(String userId, String taskId) async {
    await _tasks(userId).doc(taskId).delete();
  }

  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) async {
    await _tasks(userId)
        .doc(taskId)
        .update({'isCompleted': isCompleted, 'updatedAt': Timestamp.now()});
  }
}
