import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  const AuthRemoteDataSource(this.firebaseAuth);

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw StateError('Unable to retrieve authenticated user.');
    }

    return UserModel.fromFirebase(user);
  }

  Future<UserModel> register({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw StateError('Unable to retrieve registered user.');
    }

    return UserModel.fromFirebase(user);
  }

  Future<void> logout() {
    return firebaseAuth.signOut();
  }

  Stream<UserModel?> watchAuthState() {
    return firebaseAuth.authStateChanges().map((user) {
      if (user == null) {
        return null;
      }

      return UserModel.fromFirebase(user);
    });
  }
}
