import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';
import '../providers/task_controller.dart';
import 'task_form_screen.dart';

class TaskDetailsScreen extends ConsumerWidget {
  final String userId;
  final String taskId;

  const TaskDetailsScreen({
    super.key,
    required this.userId,
    required this.taskId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider(userId));

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),

      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (error, stackTrace) => Center(child: Text(error.toString())),

        data: (items) {
          TaskEntity? selectedTask;

          for (final item in items) {
            if (item.id == taskId) {
              selectedTask = item;
              break;
            }
          }

          if (selectedTask == null) {
            return const Center(child: Text('Task not found.'));
          }

          final task = selectedTask;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),

                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      Icon(
                        task.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.pending_actions_rounded,
                        size: 64,
                        color: task.isCompleted
                            ? Colors.green
                            : Theme.of(context).colorScheme.primary,
                      ),

                      const SizedBox(height: 24),

                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 24),

                      _detail(
                        'Status',
                        task.isCompleted ? 'Completed' : 'Pending',
                      ),

                      _detail('Priority', task.priority.name.toUpperCase()),

                      _detail(
                        'Due date',
                        DateFormat('dd MMM yyyy').format(task.dueDate),
                      ),

                      _detail(
                        'Created on',
                        DateFormat('dd MMM yyyy, hh:mm a')
                            .format(task.createdAt),
                      ),

                      const Divider(),

                      const SizedBox(height: 16),

                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        task.description.isEmpty
                            ? 'No description provided.'
                            : task.description,
                      ),

                      const SizedBox(height: 32),

                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit_outlined),

                        label: const Text('Edit Task'),

                        onPressed: () async {
                          final result = await Navigator.of(context)
                              .push<TaskWriteResult>(
                                MaterialPageRoute(
                                  builder: (_) => TaskFormScreen(
                                    userId: userId,
                                    task: task,
                                  ),
                                ),
                              );

                          if (!context.mounted || result == null) {
                            return;
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                result == TaskWriteResult.synced
                                    ? 'Task updated.'
                                    : 'Update pending confirmation.',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
