import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> login({required String email, required String password}) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final login = ref.read(loginUseCaseProvider);

      await login(email: email, password: password);
    });
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final register = ref.read(registerUseCaseProvider);

      await register(email: email, password: password);
    });
  }

  Future<void> logout() async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final logout = ref.read(logoutUseCaseProvider);

      await logout();
    });
  }
}
