import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class SignUpWithEmailUseCase {
  final AuthRepository repository;

  SignUpWithEmailUseCase(this.repository);

  Future<AuthSession> call({
    required String email,
    required String password,
  }) {
    return repository.signUpWithEmail(
      email: email,
      password: password,
    );
  }
}
