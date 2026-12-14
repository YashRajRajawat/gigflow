import 'package:flutter_test/flutter_test.dart';
import 'package:gigflow/features/tasks/domain/entities/task_entity.dart';

void main() {
  late TaskEntity task;

  setUp(() {
    task = TaskEntity(
      id: 'task-001',
      title: 'Submit proposal',
      description: 'Prepare the client proposal',
      dueDate: DateTime(2026, 12, 20),
      priority: TaskPriority.high,
      createdAt: DateTime(2026, 12, 14),
      updatedAt: DateTime(2026, 12, 14),
    );
  });

  group('TaskEntity', () {
    test('Creates a task with correct properties', () {
      expect(task.id, 'task-001');
      expect(task.title, 'Submit proposal');
      expect(task.priority, TaskPriority.high);
      expect(task.dueDate, DateTime(2026, 12, 20));
    });

    test('New tasks are incomplete by default', () {
      expect(task.isCompleted, isFalse);
    });

    test('copyWith updates the task title', () {
      final updatedTask = task.copyWith(
        title: 'Updated proposal',
      );

      expect(updatedTask.title, 'Updated proposal');
    });

    test('copyWith preserves unchanged properties', () {
      final updatedTask = task.copyWith(
        title: 'Updated proposal',
      );

      expect(updatedTask.id, task.id);
      expect(updatedTask.description, task.description);
      expect(updatedTask.priority, task.priority);
      expect(updatedTask.dueDate, task.dueDate);
      expect(updatedTask.createdAt, task.createdAt);
    });

    test('copyWith does not mutate the original task', () {
      final updatedTask = task.copyWith(
        isCompleted: true,
      );

      expect(task.isCompleted, isFalse);
      expect(updatedTask.isCompleted, isTrue);
    });

    test('Task can be marked incomplete again', () {
      final completedTask = task.copyWith(
        isCompleted: true,
      );

      final incompleteTask = completedTask.copyWith(
        isCompleted: false,
      );

      expect(incompleteTask.isCompleted, isFalse);
    });

    test('Task priority can be updated', () {
      final updatedTask = task.copyWith(
        priority: TaskPriority.low,
      );

      expect(updatedTask.priority, TaskPriority.low);
      expect(task.priority, TaskPriority.high);
    });

    test('Task due date can be updated', () {
      final newDate = DateTime(2026, 12, 25);

      final updatedTask = task.copyWith(
        dueDate: newDate,
      );

      expect(updatedTask.dueDate, newDate);
    });
  });
}