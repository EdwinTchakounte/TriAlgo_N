class AuthSession {
  final String userId;
  final String? email;

  AuthSession({
    required this.userId,
    this.email,
  });
}
