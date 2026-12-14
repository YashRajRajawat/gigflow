import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/presentation/screens/tasks_screen.dart';
import '../providers/auth_providers.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _showRegister = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    ref.listen(authStateProvider, (previous, next) {
      if (previous?.asData?.value != null &&
          next.asData != null &&
          next.asData?.value == null) {
        setState(() {
          _showRegister = false;
        });
      }
    });

    return authState.when(
      loading: () {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },

      error: (error, stackTrace) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Unable to verify authentication.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(authStateProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      },

      data: (user) {
        if (user != null) {
          return TasksScreen(key: ValueKey(user.uid), user: user);
        }

        return _showRegister
            ? RegisterScreen(
                onLogin: () {
                  setState(() {
                    _showRegister = false;
                  });
                },
              )
            : LoginScreen(
                onRegister: () {
                  setState(() {
                    _showRegister = true;
                  });
                },
              );
      },
    );
  }
}
