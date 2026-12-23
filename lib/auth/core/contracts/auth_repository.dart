import '../models/auth_session.dart';
import '../models/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({String? tenantHint, String? returnTo});
  Future<AuthSession> completeAuthorization(Uri callback);
  Future<AuthSession?> restoreSession();
  Future<AuthSession> refreshSession();
  Future<void> logout();
  Future<AuthUser> loadCurrentUser();
  Future<bool> isAuthenticated();
  Future<AuthSession?> loginWithCredentials({
    required String username,
    required String password,
    String? tenantHint,
  });

  Future<AuthSession> verifyMfa({required String code});

  Future<AuthSession> startSso({required String provider, String? tenantHint});
}
