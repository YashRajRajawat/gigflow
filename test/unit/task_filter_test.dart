import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gigflow/features/tasks/domain/entities/task_entity.dart';
import 'package:gigflow/features/tasks/presentation/providers/task_providers.dart';
import 'package:gigflow/features/tasks/presentation/providers/task_filter_provider.dart';

void main() {
  const userId = 'test-user';

  late ProviderContainer container;

  final tasks = [
    TaskEntity(
      id: '1',
      title: 'High priority task',
      description: 'Test description',
      dueDate: DateTime(2026, 12, 20),
      priority: TaskPriority.high,
      createdAt: DateTime(2026, 12, 14),
      updatedAt: DateTime(2026, 12, 14),
    ),
    TaskEntity(
      id: '2',
      title: 'Low priority task',
      description: 'Test description',
      dueDate: DateTime(2026, 12, 16),
      priority: TaskPriority.low,
      isCompleted: true,
      createdAt: DateTime(2026, 12, 14),
      updatedAt: DateTime(2026, 12, 14),
    ),
    TaskEntity(
      id: '3',
      title: 'Medium priority task',
      description: 'Test description',
      dueDate: DateTime(2026, 12, 18),
      priority: TaskPriority.medium,
      createdAt: DateTime(2026, 12, 14),
      updatedAt: DateTime(2026, 12, 14),
    ),
  ];

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        tasksProvider(userId).overrideWith(
          (ref) => Stream.value(tasks),
        ),
      ],
    );

    container.listen(
      filteredTasksProvider(userId),
      (_, _) {},
    );

    await container.read(
      tasksProvider(userId).future,
    );
  });

  tearDown(() {
    container.dispose();
  });

  List<TaskEntity> getFilteredTasks() {
    return container
        .read(filteredTasksProvider(userId))
        .asData!
        .value;
  }

  group('Task filtering and sorting', () {
    test('Displays all tasks by default', () {
      expect(getFilteredTasks().length, 3);
    });

    test('Sorts tasks by earliest due date', () {
      final result = getFilteredTasks();

      expect(
        result.map((task) => task.id).toList(),
        ['2', '3', '1'],
      );
    });

    test('Filters high priority tasks', () {
      container
          .read(taskFilterProvider.notifier)
          .setPriority(TaskPriority.high);

      final result = getFilteredTasks();

      expect(result.length, 1);
      expect(result.first.priority, TaskPriority.high);
    });

    test('Filters low priority tasks', () {
      container
          .read(taskFilterProvider.notifier)
          .setPriority(TaskPriority.low);

      final result = getFilteredTasks();

      expect(result.length, 1);
      expect(result.first.priority, TaskPriority.low);
    });

    test('Filters completed tasks', () {
      container
          .read(taskFilterProvider.notifier)
          .setStatus(TaskStatusFilter.completed);

      final result = getFilteredTasks();

      expect(result.length, 1);
      expect(result.first.isCompleted, isTrue);
    });

    test('Filters pending tasks', () {
      container
          .read(taskFilterProvider.notifier)
          .setStatus(TaskStatusFilter.pending);

      final result = getFilteredTasks();

      expect(result.length, 2);
      expect(
        result.every((task) => !task.isCompleted),
        isTrue,
      );
    });

    test('Combines priority and status filters', () {
      final notifier = container.read(
        taskFilterProvider.notifier,
      );

      notifier.setPriority(TaskPriority.high);
      notifier.setStatus(TaskStatusFilter.pending);

      final result = getFilteredTasks();

      expect(result.length, 1);
      expect(result.first.id, '1');
    });

    test('Returns empty list when no tasks match', () {
      final notifier = container.read(
        taskFilterProvider.notifier,
      );

      notifier.setPriority(TaskPriority.high);
      notifier.setStatus(TaskStatusFilter.completed);

      expect(getFilteredTasks(), isEmpty);
    });

    test('Reset restores all tasks', () {
      final notifier = container.read(
        taskFilterProvider.notifier,
      );

      notifier.setPriority(TaskPriority.high);
      notifier.setStatus(TaskStatusFilter.pending);
      notifier.reset();

      expect(getFilteredTasks().length, 3);
    });

    test('Sorting does not mutate original task list', () {
      getFilteredTasks();

      expect(
        tasks.map((task) => task.id).toList(),
        ['1', '2', '3'],
      );
    });
  });
}