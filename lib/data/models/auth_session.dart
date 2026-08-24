class AuthSession {
  const AuthSession({
    required this.operatorId,
    required this.role,
    required this.accessToken,
  });

  final String operatorId;
  final String role;
  final String accessToken;
}

class AuthSessionStore {
  AuthSession? _current;

  AuthSession? get current => _current;
  bool get isAuthenticated => _current != null;

  void save(AuthSession session) => _current = session;
  void clear() => _current = null;
}
