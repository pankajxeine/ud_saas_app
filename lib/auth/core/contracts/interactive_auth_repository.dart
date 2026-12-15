import '../models/auth_session.dart';

/// Optional first-party login capabilities implemented by the Fastify
/// interaction repository. The normal AuthRepository contract remains shared.
abstract interface class InteractiveAuthRepository {
  Future<AuthSession> loginWithCredentials({
    required String username,
    required String password,
    String? tenantHint,
  });

  Future<AuthSession> verifyMfa({required String code});

  Future<AuthSession> completeAuthorization(Uri callback);

  Future<void> startSso({required String provider, String? tenantHint});
}
