import 'package:dio/dio.dart';

import '../config/auth_config.dart';
import '../contracts/browser_adapter.dart';
import '../contracts/oauth_transaction_store.dart';
import '../models/auth_session.dart';
import '../models/auth_user.dart';
import '../security/oidc_token_validator.dart';
import '../security/access_token_validator.dart';
import '../security/pkce_service.dart';
import 'auth_session_manager.dart';

class MfaRequiredException implements Exception {
  const MfaRequiredException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthFlowService {
  AuthFlowService({
    required AuthConfig config,
    required Dio dio,
    required BrowserAuthAdapter browser,
    required OAuthTransactionStore transactions,
    required OidcTokenValidator validator,
    required AccessTokenValidator accessTokenValidator,
    required AuthSessionManager sessionManager,
    required String interactionStartPath,
    required String credentialsPathTemplate,
    required String mfaPathTemplate,
    String ssoProviderParameter = 'provider',
    PkceService? pkce,
  }) : _config = config,
       _dio = dio,
       _browser = browser,
       _transactions = transactions,
       _validator = validator,
       _accessTokenValidator = accessTokenValidator,
       _sessionManager = sessionManager,
       _interactionStartPath = interactionStartPath,
       _credentialsPathTemplate = credentialsPathTemplate,
       _mfaPathTemplate = mfaPathTemplate,
       _ssoProviderParameter = ssoProviderParameter,
       _pkce = pkce ?? PkceService();

  final AuthConfig _config;
  final Dio _dio;
  final BrowserAuthAdapter _browser;
  final OAuthTransactionStore _transactions;
  final OidcTokenValidator _validator;
  final AccessTokenValidator _accessTokenValidator;
  final AuthSessionManager _sessionManager;
  final PkceService _pkce;

  final String _interactionStartPath;
  final String _credentialsPathTemplate;
  final String _mfaPathTemplate;
  final String _ssoProviderParameter;

  // ------------------------------------------------------------
  // Credential login
  // ------------------------------------------------------------

  Future<AuthSession> loginWithCredentials({
    required String username,
    required String password,
    String? tenantHint,
    String? clientId,
    String? redirectUri,
  }) async {
    if (username.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Username and password are required.');
    }

    final pair = _pkce.createPair();

    final transaction = _newTransaction(
      pair: pair,
      tenantHint: tenantHint,
      clientId: clientId,
      redirectUri: redirectUri,
    );

    await _saveTransaction(transaction);

    final started = await _dio.postUri(
      _config.endpoint(_interactionStartPath),
      data: {
        'client_id': clientId ?? _config.clientId,
        'redirect_uri': redirectUri ?? _config.redirectUri,
        'response_type': 'code',
        'scope': _config.scopes.join(' '),
        'state': transaction['state'],
        'nonce': transaction['nonce'],
        'code_challenge': pair.challenge,
        'code_challenge_method': 'S256',
        'audience': _config.apiAudience,
        if (tenantHint != null && tenantHint.trim().isNotEmpty)
          'tenant': tenantHint.trim(),
      },
    );

    final startData = _asMap(started.data);

    final interactionId = startData['interaction_id']?.toString();

    if (interactionId == null || interactionId.isEmpty) {
      throw StateError('Auth Service did not return an interaction_id.');
    }

    transaction['interaction_id'] = interactionId;
    await _saveTransaction(transaction);

    final credentialsResponse = await _dio.postUri(
      _config.endpoint(
        _interactionPath(_credentialsPathTemplate, interactionId),
      ),
      data: {'username': username.trim(), 'password': password},
    );

    return _handleInteractionResponse(credentialsResponse.data);
  }

  // ------------------------------------------------------------
  // MFA
  // ------------------------------------------------------------

  Future<AuthSession> verifyMfa({required String code}) async {
    if (code.trim().isEmpty) {
      throw ArgumentError('MFA code is required.');
    }

    final transaction = await _readTransaction();

    final interactionId = transaction['interaction_id']?.toString();

    if (interactionId == null || interactionId.isEmpty) {
      throw StateError('No pending MFA interaction.');
    }

    final response = await _dio.postUri(
      _config.endpoint(_interactionPath(_mfaPathTemplate, interactionId)),
      data: {'code': code.trim()},
    );

    return _handleInteractionResponse(response.data);
  }

  // ------------------------------------------------------------
  // SSO
  // ------------------------------------------------------------

  Future<AuthSession> startSso({
    required String provider,
    String? tenantHint,
  }) async {
    final normalizedProvider = provider.trim().toLowerCase();

    if (normalizedProvider.isEmpty) {
      throw ArgumentError('SSO provider is required.');
    }

    // The same PKCE pair must be used for the stored verifier
    // and the authorization request challenge.
    final pair = _pkce.createPair();

    final transaction = _newTransaction(
      pair: pair,
      tenantHint: tenantHint,
      provider: normalizedProvider,
    );

    await _saveTransaction(transaction);

    final query = <String, String>{
      'response_type': 'code',
      'client_id': _config.clientId,
      'redirect_uri': _config.redirectUri,
      'scope': _config.scopes.join(' '),
      'state': transaction['state']!,
      'nonce': transaction['nonce']!,
      'code_challenge': pair.challenge,
      'code_challenge_method': 'S256',
      'audience': _config.apiAudience,
      _ssoProviderParameter: normalizedProvider,
      if (tenantHint != null && tenantHint.trim().isNotEmpty)
        'tenant': tenantHint.trim(),
    };

    final authorizationUri = _config
        .endpoint(_config.authorizationPath)
        .replace(queryParameters: query);

    final callback = await _browser.authorize(
      authorizationUri,
      _config.redirectUri,
    );

    return completeAuthorization(callback);
  }

  // ------------------------------------------------------------
  // Authorization callback and code exchange
  // ------------------------------------------------------------

  Future<AuthSession> completeAuthorization(Uri callback) async {
    final transaction = await _readTransaction();

    final error = callback.queryParameters['error'];

    if (error != null) {
      final description =
          callback.queryParameters['error_description'] ?? error;

      await _clearTransaction();
      throw StateError(description);
    }

    final expectedState = transaction['state'];

    if (expectedState == null ||
        callback.queryParameters['state'] != expectedState) {
      await _clearTransaction();
      throw StateError('OAuth state validation failed.');
    }

    final code = callback.queryParameters['code'];

    if (code == null || code.isEmpty) {
      await _clearTransaction();
      throw StateError('Missing authorization code.');
    }

    final verifier = transaction['verifier'];
    final nonce = transaction['nonce'];
    final clientId = transaction['client_id'] ?? _config.clientId;
    final redirectUri = transaction['redirect_uri'] ?? _config.redirectUri;

    if (verifier == null || nonce == null) {
      await _clearTransaction();
      throw StateError('Incomplete OAuth transaction.');
    }

    // A network failure here should not clear the transaction.
    // The callback can be retried while the authorization code
    // remains valid.
    final response = await _dio.postUri(
      _config.endpoint(_config.tokenPath),
      data: {
        'grant_type': 'authorization_code',
        'client_id': clientId,
        'code': code,
        'redirect_uri': redirectUri,
        'code_verifier': verifier,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final session = AuthSession.fromTokenResponse(_asMap(response.data));

    if (session.isExpired) {
      throw const FormatException(
        'Token response contains missing or invalid expires_in.',
      );
    }

    // 1. Validate ID token.
    final idToken = session.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw StateError('OIDC response missing id_token.');
    }

    await _validator.validate(
      idToken: idToken,
      issuer: _config.issuer,
      clientId: clientId,
      nonce: nonce,
    );

    // 2. Validate access token.
    if (session.accessToken.isEmpty) {
      throw StateError('OIDC response missing access_token.');
    }

    await _accessTokenValidator.validate(session.accessToken);

    // 3. Save session only after both validations succeed.
    await _sessionManager.saveSession(session);

    await _clearTransaction();

    return session;
  }

  // ------------------------------------------------------------
  // Interaction response handling
  // ------------------------------------------------------------

  Future<AuthSession> _handleInteractionResponse(dynamic responseData) async {
    final response = _asMap(responseData);
    final status = response['status']?.toString();

    if (status == 'mfa_required') {
      final transaction = await _readTransaction();

      final interactionId =
          response['interaction_id']?.toString() ??
          transaction['interaction_id']?.toString();

      if (interactionId == null || interactionId.isEmpty) {
        throw StateError('MFA interaction ID is missing.');
      }

      transaction['interaction_id'] = interactionId;
      await _saveTransaction(transaction);

      throw MfaRequiredException(
        response['message']?.toString() ?? 'Enter your authenticator code.',
      );
    }

    if (status != 'authorized') {
      throw StateError(
        response['message']?.toString() ?? 'Authentication interaction failed.',
      );
    }

    // Support the Fastify repository response format:
    // { "status": "authorized", "redirect_uri": "..." }
    final redirectUri = response['redirect_uri']?.toString();

    if (redirectUri != null && redirectUri.isNotEmpty) {
      return completeAuthorization(Uri.parse(redirectUri));
    }

    // Support the OAuth repository response format:
    // { "status": "authorized", "code": "...", "state": "..." }
    final code = response['code']?.toString();

    if (code == null || code.isEmpty) {
      throw StateError('Auth Service did not return an authorization code.');
    }

    final transaction = await _readTransaction();

    final state = response['state']?.toString() ?? transaction['state'];

    if (state == null || state.isEmpty) {
      throw StateError('OAuth state is missing.');
    }

    final callback = Uri.parse(
      _config.redirectUri,
    ).replace(queryParameters: {'code': code, 'state': state});

    return completeAuthorization(callback);
  }

  // ------------------------------------------------------------
  // User profile
  // ------------------------------------------------------------

  Future<Map<String, dynamic>> loadUserInfo(String accessToken) async {
    final response = await _dio.getUri(
      _config.endpoint(_config.userInfoPath),
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      ),
    );

    return _asMap(response.data);
  }

  Future<AuthUser> loadCurrentUser() async {
    final session = await _sessionManager.restoreSession();

    if (session == null) {
      throw StateError('Not authenticated.');
    }

    // Access token is opaque. Never decode it as a JWT.
    final profile = await loadUserInfo(session.accessToken);

    return AuthUser(
      id: (profile['sub'] ?? profile['id'] ?? '').toString(),
      email: profile['email']?.toString(),
      name: profile['name']?.toString(),
      applicationId: profile['application_id']?.toString(),
      tenantId: profile['tenant_id']?.toString(),
      membershipId: profile['membership_id']?.toString(),
      roles: _stringList(profile['roles']),
      permissions: _stringList(profile['permissions']),
    );
  }

  // ------------------------------------------------------------
  // Transaction helpers
  // ------------------------------------------------------------

  Map<String, String> _newTransaction({
    required PkcePair pair,
    String? tenantHint,
    String? provider,
    String? clientId,
    String? redirectUri,
  }) {
    return {
      'state': _pkce.randomUrlSafe(32),
      'nonce': _pkce.randomUrlSafe(32),
      'verifier': pair.verifier,
      if (tenantHint != null && tenantHint.isNotEmpty)
        'tenant_hint': tenantHint,
      if (provider != null && provider.isNotEmpty) 'provider': provider,
      if (clientId != null && clientId.isNotEmpty) 'client_id': clientId,
      if (redirectUri != null && redirectUri.isNotEmpty)
        'redirect_uri': redirectUri,
    };
  }

  Future<void> _saveTransaction(Map<String, String> transaction) {
    return _transactions.save(transaction);
  }

  Future<Map<String, String>> _readTransaction() async {
    final values = await _transactions.read();

    if (values == null) {
      throw StateError('OAuth transaction not found or expired.');
    }

    return values.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<void> _clearTransaction() {
    return _transactions.clear();
  }

  String _interactionPath(String template, String id) {
    return template.replaceAll('{interactionId}', Uri.encodeComponent(id));
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is! Map) {
      throw const FormatException('Auth Service returned an invalid response.');
    }

    return Map<String, dynamic>.from(value);
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }
}
