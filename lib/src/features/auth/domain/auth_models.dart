class AuthUser {
  final String id;
  final String? email;
  final String? phone;
  final String? displayName;

  const AuthUser({
    required this.id,
    this.email,
    this.phone,
    this.displayName,
  });
}

class AuthSession {
  final AuthUser user;

  const AuthSession({required this.user});
}
