import 'package:material_ui/material_ui.dart';

import '../../domain/entities/task_entity.dart';

class TaskSummary extends StatelessWidget {
  final List<TaskEntity> tasks;

  const TaskSummary({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;

    final completed = tasks.where((task) => task.isCompleted).length;

    final pending = total - completed;

    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your progress',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: _stat('Total', total)),
                Expanded(child: _stat('Pending', pending)),
                Expanded(child: _stat('Completed', completed)),
              ],
            ),

            const SizedBox(height: 20),

            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),

            const SizedBox(height: 10),

            Text('${(progress * 100).round()}% completed'),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    );
  }
}
