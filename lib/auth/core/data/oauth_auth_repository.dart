// import 'package:dio/dio.dart';
import '../config/auth_config.dart';
import '../contracts/auth_repository.dart';
import '../contracts/browser_adapter.dart';
import '../contracts/token_storage.dart';
import '../contracts/oauth_transaction_store.dart';
import '../models/auth_session.dart';
import '../models/auth_user.dart';
// import '../security/oidc_token_validator.dart';
import '../security/pkce_service.dart';
import 'auth_session_manager.dart';
import 'auth_flow_service.dart';

class OAuthAuthRepository implements AuthRepository {
  OAuthAuthRepository({
    required AuthConfig config,
    // required Dio dio,
    required BrowserAuthAdapter browser,
    required TokenStorage storage,
    // required OidcTokenValidator validator,
    required OAuthTransactionStore transactionStore,
    PkceService? pkce,
    required AuthSessionManager sessionManager,
    required AuthFlowService authFlow,
  }) : _c = config,
       // _dio = dio,
       _browser = browser,
       _storage = storage,
       // _validator = validator,
       _transactions = transactionStore,
       _pkce = pkce ?? PkceService(),
       _sessionManager = sessionManager,
       _authFlow = authFlow;

  final AuthConfig _c;
  // final Dio _dio;
  final BrowserAuthAdapter _browser;
  final TokenStorage _storage;
  //final OidcTokenValidator _validator;
  final OAuthTransactionStore _transactions;
  final PkceService _pkce;
  final AuthSessionManager _sessionManager;
  final AuthFlowService _authFlow;

  @override
  Future<AuthSession> login({String? tenantHint, String? returnTo}) async {
    final pair = _pkce.createPair();
    final state = _pkce.randomUrlSafe(32);
    final nonce = _pkce.randomUrlSafe(32);
    final verifier = pair.verifier;
    await _transactions.save({
      'state': state,
      'nonce': nonce,
      'verifier': verifier,
    });
    final q = <String, String>{
      'response_type': 'code',
      'client_id': _c.clientId,
      'redirect_uri': _c.redirectUri,
      'scope': _c.scopes.join(' '),
      'state': state,
      'nonce': nonce,
      'code_challenge': pair.challenge,
      'code_challenge_method': 'S256',
      'audience': _c.apiAudience,
      if (tenantHint != null) 'tenant': tenantHint,
    };
    return _authFlow.completeAuthorization(
      await _browser.authorize(
        _c.endpoint(_c.authorizationPath).replace(queryParameters: q),
        _c.redirectUri,
      ),
    );
  }

  /// Web callback page calls this after returning to the registered redirect URI.
  @override
  Future<AuthSession> completeAuthorization(Uri callback) {
    return _authFlow.completeAuthorization(callback);
  }

  @override
  Future<AuthSession?> loginWithCredentials({
    required String username,
    required String password,
    String? tenantHint,
  }) async {
    return _authFlow.loginWithCredentials(
      username: username,
      password: password,
      tenantHint: tenantHint,
    );
  }

  @override
  Future<AuthSession> verifyMfa({required String code}) {
    return _authFlow.verifyMfa(code: code);
  }

  @override
  Future<AuthSession> startSso({required String provider, String? tenantHint}) {
    return _authFlow.startSso(provider: provider, tenantHint: tenantHint);
  }

  @override
  Future<AuthUser> loadCurrentUser() {
    return _authFlow.loadCurrentUser();
  }

  @override
  Future<AuthSession?> restoreSession() {
    return _sessionManager.restoreSession();
  }

  @override
  Future<AuthSession> refreshSession() {
    return _sessionManager.refreshSession();
  }

  @override
  Future<bool> isAuthenticated() {
    return _sessionManager.isAuthenticated();
  }

  @override
  Future<void> logout() async {
    final session = await _storage.read();

    await _sessionManager.clearSession();

    await _browser.openExternal(
      _c
          .endpoint(_c.logoutPath)
          .replace(
            queryParameters: {
              if (session?.idToken != null) 'id_token_hint': session!.idToken!,
              'client_id': _c.clientId,
              'post_logout_redirect_uri': _c.redirectUri,
            },
          ),
    );
  }
}
