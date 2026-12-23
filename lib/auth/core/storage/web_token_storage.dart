import '../contracts/token_storage.dart';
import '../models/auth_session.dart';

/// Intentionally memory-only. A page reload drops the browser session.
class WebTokenStorage implements TokenStorage {
  AuthSession? _session;
  @override
  Future<void> save(AuthSession s) async {
    _session = s;
  }

  @override
  Future<AuthSession?> read() async => _session;
  @override
  Future<void> clear() async {
    _session = null;
  }
}
