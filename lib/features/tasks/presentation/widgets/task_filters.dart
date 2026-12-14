import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import '../providers/task_filter_provider.dart';

class TaskFilters extends ConsumerWidget {
  const TaskFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Filters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const Spacer(),

            TextButton(onPressed: notifier.reset, child: const Text('Reset')),
          ],
        ),

        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('All priorities'),
              selected: filter.priority == null,
              onSelected: (_) {
                notifier.setPriority(null);
              },
            ),

            ...TaskPriority.values.map(
              (priority) => ChoiceChip(
                label: Text(
                  priority.name[0].toUpperCase() + priority.name.substring(1),
                ),
                selected: filter.priority == priority,
                onSelected: (_) {
                  notifier.setPriority(priority);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: TaskStatusFilter.values
              .map(
                (status) => ChoiceChip(
                  label: Text(
                    status.name[0].toUpperCase() + status.name.substring(1),
                  ),
                  selected: filter.status == status,
                  onSelected: (_) {
                    notifier.setStatus(status);
                  },
                ),
              )
              .toList(),
        ),

        const SizedBox(height: 12),

        const Row(
          children: [
            Icon(Icons.sort_rounded, size: 18),
            SizedBox(width: 6),
            Text('Earliest due date first'),
          ],
        ),
      ],
    );
  }
}
