import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../../core/config/local_storage.dart';
import '../../../tenant/model/tenant_config.dart';

/// Result returned by the embedded first-party login API.
sealed class EmbeddedLoginResult {
  const EmbeddedLoginResult();
}

class EmbeddedLoginAuthorized extends EmbeddedLoginResult {
  const EmbeddedLoginAuthorized(this.callbackUri);
  final Uri callbackUri;
}

class EmbeddedLoginMfaRequired extends EmbeddedLoginResult {
  const EmbeddedLoginMfaRequired(this.message);
  final String message;
}

/// Starts a credential form inside the Flutter app while keeping token
/// issuance in the central OIDC token endpoint.
///
/// This client never receives an access token from the credential endpoint.
/// It receives a one-time authorization-code callback and lets AuthService
/// perform the normal PKCE token exchange.
class EmbeddedLoginClient {
  EmbeddedLoginClient({required this.issuer, Dio? dio}) : _dio = dio ?? Dio();

  final String issuer;
  final Dio _dio;
  String? _transactionId;

  String _random(int bytes) => base64UrlEncode(
    List<int>.generate(bytes, (_) => Random.secure().nextInt(256)),
  ).replaceAll('=', '');

  Future<void> _begin(TenantConfig config) async {
    final verifier = _random(64);
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final state = _random(32);
    final nonce = _random(32);
    final storage = AppLocalStorage();
    await storage.save('oidc.code_verifier', verifier);
    await storage.save('oidc.state', state);
    await storage.save('oidc.nonce', nonce);
    await storage.save(StorageKeys.tenantId.name, config.tenantId);
    await storage.save(
      StorageKeys.selectedApplicationId.name,
      config.applicationId,
    );

    final response = await _dio.post<dynamic>(
      '${issuer.replaceAll(RegExp(r'\/$'), '')}/v1/embedded/login/start',
      data: {
        'clientId': config.clientId,
        'redirectUri': config.redirectUri,
        'tenantId': config.tenantId,
        'scope': 'openid profile email offline_access',
        'state': state,
        'nonce': nonce,
        'codeChallenge': challenge,
        'codeChallengeMethod': 'S256',
      },
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    _transactionId = body['transactionId']?.toString();
    if (_transactionId == null || _transactionId!.isEmpty) {
      throw StateError(
        'Auth service did not create an embedded login transaction.',
      );
    }
  }

  Future<EmbeddedLoginResult> login({
    required TenantConfig config,
    required String username,
    required String password,
  }) async {
    await _begin(config);
    final response = await _dio.post<dynamic>(
      '${issuer.replaceAll(RegExp(r'\/$'), '')}/v1/embedded/login/$_transactionId/credentials',
      data: {'username': username.trim(), 'password': password},
    );
    return _result(response.data);
  }

  Future<EmbeddedLoginResult> verifyMfa({required String code}) async {
    final id = _transactionId;
    if (id == null) throw StateError('There is no pending embedded login.');
    final response = await _dio.post<dynamic>(
      '${issuer.replaceAll(RegExp(r'\/$'), '')}/v1/embedded/login/$id/mfa',
      data: {'code': code.trim()},
    );
    return _result(response.data);
  }

  EmbeddedLoginResult _result(dynamic data) {
    final body = Map<String, dynamic>.from(data as Map);
    if (body['status'] == 'mfa_required') {
      return EmbeddedLoginMfaRequired(
        body['message']?.toString() ?? 'Enter your authenticator code.',
      );
    }
    final callback = body['redirectUri']?.toString();
    if (body['status'] != 'authorized' ||
        callback == null ||
        callback.isEmpty) {
      throw StateError(body['message']?.toString() ?? 'Embedded login failed.');
    }
    _transactionId = null;
    return EmbeddedLoginAuthorized(Uri.parse(callback));
  }
}
