import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

import '../../domain/entities/task_entity.dart';

import '../providers/task_providers.dart';
import '../providers/task_controller.dart';
import '../providers/task_filter_provider.dart';

import '../widgets/task_card.dart';
import '../widgets/task_filters.dart';
import '../widgets/task_summary.dart';

import 'task_form_screen.dart';
import 'task_details_screen.dart';

class TasksScreen extends ConsumerStatefulWidget {
  final UserEntity user;

  const TasksScreen({super.key, required this.user});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final Set<String> _busyTasks = {};

  String get _userId => widget.user.uid;

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openTaskForm({TaskEntity? task}) async {
    final result = await Navigator.of(context).push<TaskWriteResult>(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(userId: _userId, task: task),
      ),
    );

    if (!mounted || result == null) return;

    if (result == TaskWriteResult.pending) {
      _showMessage('Change pending server confirmation.');
    } else {
      _showMessage(
        task == null
            ? 'Task created successfully.'
            : 'Task updated successfully.',
      );
    }
  }

  void _viewTask(TaskEntity task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskDetailsScreen(userId: _userId, taskId: task.id),
      ),
    );
  }

  Future<void> _toggleTask(TaskEntity task, bool isCompleted) async {
    if (_busyTasks.contains(task.id)) return;

    setState(() {
      _busyTasks.add(task.id);
    });

    try {
      final result = await ref
          .read(taskControllerProvider)
          .toggleCompletion(_userId, task.id, isCompleted);

      if (result == TaskWriteResult.pending) {
        _showMessage('Status change pending confirmation.');
      }
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyTasks.remove(task.id);
        });
      }
    }
  }

  Future<void> _deleteTask(TaskEntity task) async {
    if (_busyTasks.contains(task.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),

        content: Text(
          'Are you sure you want to delete "${task.title}"? '
          'This action cannot be undone.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _busyTasks.contains(task.id)) {
      return;
    }

    setState(() {
      _busyTasks.add(task.id);
    });

    try {
      final result = await ref
          .read(taskControllerProvider)
          .deleteTask(_userId, task.id);

      _showMessage(
        result == TaskWriteResult.synced
            ? 'Task deleted successfully.'
            : 'Deletion pending confirmation.',
      );
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyTasks.remove(task.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(tasksProvider(_userId));

    final filteredTasks = ref.watch(filteredTasksProvider(_userId));

    final authState = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      if (next.hasError) {
        _showMessage(next.error.toString());
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GigFlow',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            tooltip: 'Logout',

            onPressed: authState.isLoading
                ? null
                : () async {
                    await ref.read(authControllerProvider.notifier).logout();
                  },

            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: authState.isLoading ? null : () => _openTaskForm(),

        icon: const Icon(Icons.add_rounded),

        label: const Text('New Task'),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),

            child: allTasks.when(
              loading: () => const Center(child: CircularProgressIndicator()),

              error: (error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48),

                        const SizedBox(height: 16),

                        Text(error.toString(), textAlign: TextAlign.center),

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: () {
                            ref.invalidate(tasksProvider(_userId));
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              },

              data: (tasks) {
                final visibleTasks =
                    filteredTasks.asData?.value ?? <TaskEntity>[];

                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),

                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              'My Tasks',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              widget.user.email,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),

                            const SizedBox(height: 20),

                            TaskSummary(tasks: tasks),

                            const SizedBox(height: 16),

                            const TaskFilters(),

                            const SizedBox(height: 20),

                            Text(
                              '${visibleTasks.length} tasks',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),

                    if (visibleTasks.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(32),

                          child: Column(
                            children: [
                              Icon(
                                tasks.isEmpty
                                    ? Icons.assignment_outlined
                                    : Icons.filter_list_off,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),

                              const SizedBox(height: 16),

                              Text(
                                tasks.isEmpty
                                    ? 'No tasks yet'
                                    : 'No matching tasks',

                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                tasks.isEmpty
                                    ? 'Create your first task to get started.'
                                    : 'Try changing your filters.',
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 16),

                              if (tasks.isEmpty)
                                TextButton(
                                  onPressed: () {
                                    _openTaskForm();
                                  },
                                  child: const Text('Create a task'),
                                )
                              else
                                TextButton(
                                  onPressed: () {
                                    ref
                                        .read(taskFilterProvider.notifier)
                                        .reset();
                                  },
                                  child: const Text('Reset filters'),
                                ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),

                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final task = visibleTasks[index];

                            final isBusy = _busyTasks.contains(task.id);

                            return IgnorePointer(
                              ignoring: isBusy,

                              child: Opacity(
                                opacity: isBusy ? 0.6 : 1,

                                child: TaskCard(
                                  key: ValueKey(task.id),
                                  task: task,

                                  onTap: () {
                                    _viewTask(task);
                                  },

                                  onEdit: () {
                                    _openTaskForm(task: task);
                                  },

                                  onDelete: () {
                                    _deleteTask(task);
                                  },

                                  onToggle: (value) {
                                    _toggleTask(task, value);
                                  },
                                ),
                              ),
                            );
                          }, childCount: visibleTasks.length),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
