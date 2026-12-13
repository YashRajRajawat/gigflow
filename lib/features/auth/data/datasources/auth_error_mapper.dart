import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/auth_exception.dart';

class AuthErrorMapper {
  static AuthException fromFirebase(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return const AuthException('Please enter a valid email address.');

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthException('Incorrect email or password.');

      case 'email-already-in-use':
        return const AuthException(
          'An account already exists with this email.',
        );

      case 'weak-password':
        return const AuthException('Please choose a stronger password.');

      case 'user-disabled':
        return const AuthException('This account has been disabled.');

      case 'network-request-failed':
        return const AuthException('Please check your internet connection.');

      case 'too-many-requests':
        return const AuthException(
          'Too many attempts. Please try again later.',
        );

      case 'operation-not-allowed':
        return const AuthException(
          'Email and password authentication is unavailable.',
        );

      default:
        return const AuthException('Authentication failed. Please try again.');
    }
  }
}
