// import 'package:dio/dio.dart';

import '../config/auth_config.dart';
import '../contracts/auth_repository.dart';
import '../contracts/browser_adapter.dart';
import '../contracts/interactive_auth_repository.dart';
import '../contracts/oauth_transaction_store.dart';
import '../contracts/token_storage.dart';
import '../models/auth_session.dart';
import '../models/auth_user.dart';
// import '../security/oidc_token_validator.dart';
import '../security/pkce_service.dart';
import 'auth_session_manager.dart';
import 'auth_flow_service.dart';
import '../../../tenant/repository/tenant_config_repository.dart';

class MfaRequiredException implements Exception {
  const MfaRequiredException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// First-party Flutter login UI backed by a Fastify-managed OAuth interaction.
/// The server binds the interaction to client, redirect URI, state, nonce and
/// PKCE challenge before accepting credentials.
class FastifyInteractionAuthRepository
    implements AuthRepository, InteractiveAuthRepository {
  FastifyInteractionAuthRepository({
    required AuthConfig config,
    required BrowserAuthAdapter browser,
    required TokenStorage storage,
    required OAuthTransactionStore transactionStore,
    // required OidcTokenValidator validator,
    PkceService? pkce,
    required AuthSessionManager sessionManager,
    required AuthFlowService authFlow,
    required TenantConfigRepository tenantConfigRepository,
  }) : _config = config,
       //  _dio = dio,
       _browser = browser,
       _storage = storage,
       _transactions = transactionStore,
       //  _validator = validator,
       _pkce = pkce ?? PkceService(),
       _sessionManager = sessionManager,
       _authFlow = authFlow,
       _tenantConfigRepository = tenantConfigRepository;

  final AuthConfig _config;
  // final Dio _dio;
  final BrowserAuthAdapter _browser;
  final TokenStorage _storage;
  final OAuthTransactionStore _transactions;
  // final OidcTokenValidator _validator;
  final PkceService _pkce;
  final AuthSessionManager _sessionManager;
  final AuthFlowService _authFlow;
  final TenantConfigRepository _tenantConfigRepository;

  @override
  Future<AuthSession> login({String? tenantHint, String? returnTo}) async {
    final pair = _pkce.createPair();
    final state = _pkce.randomUrlSafe(32);
    final nonce = _pkce.randomUrlSafe(32);

    // Persist the transaction across the browser redirect.
    await _transactions.save({
      'state': state,
      'nonce': nonce,
      'verifier': pair.verifier,
      if (returnTo != null && returnTo.isNotEmpty) 'return_to': returnTo,
    });

    final query = <String, String>{
      'response_type': 'code',
      'client_id': _config.clientId,
      'redirect_uri': _config.redirectUri,
      'scope': _config.scopes.join(' '),
      'state': state,
      'nonce': nonce,
      'code_challenge': pair.challenge,
      'code_challenge_method': 'S256',
      if (tenantHint != null && tenantHint.isNotEmpty) 'tenant': tenantHint,
    };

    final callback = await _browser.authorize(
      _config
          .endpoint(_config.authorizationPath)
          .replace(queryParameters: query),
      _config.redirectUri,
    );

    return _authFlow.completeAuthorization(callback);
  }

  @override
  Future<AuthSession> completeAuthorization(Uri callback) {
    return _authFlow.completeAuthorization(callback);
  }

  @override
  Future<AuthSession> loginWithCredentials({
    required String username,
    required String password,
    String? tenantHint,
  }) {
    return _loginWithTenantConfig(
      username: username,
      password: password,
      tenantHint: tenantHint,
    );
  }

  Future<AuthSession> _loginWithTenantConfig({
    required String username,
    required String password,
    String? tenantHint,
  }) async {
    final tenantConfig = await _tenantConfigRepository.load();

    return _authFlow.loginWithCredentials(
      username: username,
      password: password,
      tenantHint: tenantHint ?? tenantConfig.tenantId,
      clientId: tenantConfig.clientId,
      redirectUri: tenantConfig.redirectUri,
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
    final old = await _storage.read();
    await _storage.clear();
    await _browser.openExternal(
      _config
          .endpoint(_config.logoutPath)
          .replace(
            queryParameters: {
              if (old?.idToken != null) 'id_token_hint': old!.idToken!,
              'client_id': _config.clientId,
              'post_logout_redirect_uri': _config.redirectUri,
            },
          ),
    );
  }
}
