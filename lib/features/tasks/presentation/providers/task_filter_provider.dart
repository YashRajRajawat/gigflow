import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import 'task_providers.dart';

enum TaskStatusFilter { all, pending, completed }

class TaskFilter {
  final TaskPriority? priority;
  final TaskStatusFilter status;

  const TaskFilter({this.priority, this.status = TaskStatusFilter.all});
}

final taskFilterProvider =
    NotifierProvider.autoDispose<TaskFilterNotifier, TaskFilter>(
      TaskFilterNotifier.new,
    );

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() {
    return const TaskFilter();
  }

  void setPriority(TaskPriority? priority) {
    state = TaskFilter(priority: priority, status: state.status);
  }

  void setStatus(TaskStatusFilter status) {
    state = TaskFilter(priority: state.priority, status: status);
  }

  void reset() {
    state = const TaskFilter();
  }
}

final filteredTasksProvider = Provider.autoDispose
    .family<AsyncValue<List<TaskEntity>>, String>((ref, userId) {
      final tasks = ref.watch(tasksProvider(userId));
      final filter = ref.watch(taskFilterProvider);

      return tasks.whenData((items) {
        final filtered = items.where((task) {
          final matchesPriority =
              filter.priority == null || task.priority == filter.priority;

          final matchesStatus = switch (filter.status) {
            TaskStatusFilter.all => true,
            TaskStatusFilter.pending => !task.isCompleted,
            TaskStatusFilter.completed => task.isCompleted,
          };

          return matchesPriority && matchesStatus;
        }).toList();

        filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));

        return filtered;
      });
    });
