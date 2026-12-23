import '../models/auth_session.dart';

abstract interface class TokenStorage {
  Future<void> save(AuthSession s);
  Future<AuthSession?> read();
  Future<void> clear();
}
