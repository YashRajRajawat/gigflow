import 'package:flutter_test/flutter_test.dart';
import 'package:gigflow/core/utils/validators.dart';

void main() {
  group('Email validation', () {
    test('Accepts a valid email address', () {
      expect(
        Validators.email('user@example.com'),
        isNull,
      );
    });

    test('Rejects an empty email', () {
      expect(Validators.email(''), isNotNull);
    });

    test('Rejects an invalid email', () {
      expect(
        Validators.email('invalid-email'),
        isNotNull,
      );
    });

    test('Rejects null email', () {
      expect(Validators.email(null), isNotNull);
    });
  });

  group('Password validation', () {
    test('Accepts a valid registration password', () {
      expect(
        Validators.password('Password123'),
        isNull,
      );
    });

    test('Rejects a short password', () {
      expect(Validators.password('123'), isNotNull);
    });

    test('Rejects an empty password', () {
      expect(Validators.password(''), isNotNull);
    });

    test('Rejects an empty login password', () {
      expect(
        Validators.loginPassword(''),
        isNotNull,
      );
    });

    test('Accepts a non-empty login password', () {
      expect(
        Validators.loginPassword('Password123'),
        isNull,
      );
    });
  });

  group('Confirm password validation', () {
    test('Accepts matching passwords', () {
      expect(
        Validators.confirmPassword(
          'Password123',
          'Password123',
        ),
        isNull,
      );
    });

    test('Rejects mismatched passwords', () {
      expect(
        Validators.confirmPassword(
          'Password123',
          'Different123',
        ),
        isNotNull,
      );
    });
  });
}