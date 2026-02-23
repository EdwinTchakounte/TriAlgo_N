

import 'package:trialgo/auth/data/datasources/remote/auth_remote_datasource.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';


class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;

  AuthRepositoryImpl(this.remote);

  @override
  Future<AuthSession?> getCurrentSession() async {
    final session = remote.currentSession;
    if (session == null) return null;

    return AuthSession(
      userId: session.user.id,
      email: session.user.email,
    );
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await remote.signInWithEmail(
      email: email,
      password: password,
    );

    final user = res.session!.user;
    return AuthSession(
      userId: user.id,
      email: user.email,
    );
  }

  @override
  Future<AuthSession> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await remote.signUpWithEmail(
      email: email,
      password: password,
    );

    final user = res.session!.user;
    return AuthSession(
      userId: user.id,
      email: user.email,
    );
  }

  @override
  Future<void> signInWithGoogle() {
    return remote.signInWithGoogle();
  }

  @override
  Future<void> signOut() {
    return remote.signOut();
  }
}
