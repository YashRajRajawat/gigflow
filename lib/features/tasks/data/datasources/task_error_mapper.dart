import 'package:firebase_core/firebase_core.dart';

import '../../../../core/errors/task_exception.dart';

class TaskErrorMapper {
  static TaskException fromFirebase(FirebaseException exception) {
    switch (exception.code) {
      case 'permission-denied':
        return const TaskException(
          'You do not have permission to access this task.',
        );

      case 'unauthenticated':
        return const TaskException('Please sign in to continue.');

      case 'not-found':
        return const TaskException('The requested task could not be found.');

      case 'unavailable':
        return const TaskException('The service is temporarily unavailable.');

      case 'deadline-exceeded':
        return const TaskException('The request timed out. Please try again.');

      case 'resource-exhausted':
        return const TaskException(
          'Service limit reached. Please try again later.',
        );

      default:
        return const TaskException('Something went wrong. Please try again.');
    }
  }
}
