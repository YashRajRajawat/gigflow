import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

class TasksScreen extends ConsumerWidget {
  final UserEntity user;

  const TasksScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),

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

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.task_alt_rounded, size: 72),

              const SizedBox(height: 16),

              const Text(
                'Welcome to GigFlow!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(user.email, textAlign: TextAlign.center),

              const SizedBox(height: 16),

              const Text('You are successfully authenticated.'),
            ],
          ),
        ),
      ),
    );
  }
}
