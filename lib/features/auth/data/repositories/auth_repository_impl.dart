import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/auth_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/auth_error_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  const AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      return await remoteDataSource.login(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const AuthException('Unable to log in. Please try again.');
    }
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
  }) async {
    try {
      return await remoteDataSource.register(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const AuthException('Unable to create account. Please try again.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } on FirebaseAuthException catch (e) {
      throw AuthErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const AuthException('Unable to log out. Please try again.');
    }
  }

  @override
  Stream<UserEntity?> watchAuthState() async* {
    try {
      yield* remoteDataSource.watchAuthState();
    } on FirebaseAuthException catch (e) {
      throw AuthErrorMapper.fromFirebase(e);
    } catch (_) {
      throw const AuthException('Unable to retrieve authentication state.');
    }
  }
}
