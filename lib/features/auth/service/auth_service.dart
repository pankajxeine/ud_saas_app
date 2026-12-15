import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

import '../repository/auth_repository.dart';
import '../../../core/config/app_logger.dart';
import '../model/auth_user.dart';
import '../model/login_request.dart';
import '../model/login_response.dart';
import '../model/register_request.dart';
import '../../../core/models/api_operation_response.dart'; // <-- common response model
import '../../../core/config/local_storage.dart';
import '../repository/tenant_config_repository.dart';
import '../model/tenant_config.dart';

class AuthService {
  final AuthRepository repository;
  final String authIssuer;
  final TenantConfigRepository tenantConfigRepository;
  final Dio _oidcClient = Dio();
  final log = AppLogger.getLogger('AuthService');

  AuthService({
    required String baseUrl,
    required this.authIssuer,
    required this.tenantConfigRepository,
    Map<String, String> headers = const {},
  }) : repository = AuthRepository(baseUrl: baseUrl, headers: headers);

  /// Starts the browser-based Authorization Code + PKCE login flow.
  Future<void> startOidcLogin(TenantConfig tenantConfig) async {
    final random = Random.secure();
    final verifier = List<int>.generate(48, (_) => random.nextInt(256));
    final codeVerifier = base64UrlEncode(verifier).replaceAll('=', '');
    final challenge = base64UrlEncode(sha256.convert(utf8.encode(codeVerifier)).bytes).replaceAll('=', '');
    final state = base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256))).replaceAll('=', '');
    final nonce = base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256))).replaceAll('=', '');
    final storage = AppLocalStorage();
    await storage.save('oidc.code_verifier', codeVerifier);
    await storage.save('oidc.state', state);
    await storage.save('oidc.nonce', nonce);
    await storage.save(StorageKeys.tenantId.name, tenantConfig.tenantId);
    await storage.save(StorageKeys.selectedApplicationId.name, tenantConfig.applicationId);

    final uri = Uri.parse('$authIssuer/oauth/auth').replace(queryParameters: {
      'client_id': tenantConfig.clientId,
      'redirect_uri': tenantConfig.redirectUri,
      'response_type': 'code',
      'scope': 'openid profile email offline_access',
      'state': state,
      'nonce': nonce,
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
    });
    if (!await launchUrl(uri, mode: LaunchMode.platformDefault)) {
      throw StateError('Could not open the central authentication page');
    }
  }

  /// Exchanges the callback code for tokens and loads the OIDC user profile.
  Future<LoginResponse> completeOidcLogin(Uri callbackUri) async {
    final error = callbackUri.queryParameters['error'];
    if (error != null) throw StateError(callbackUri.queryParameters['error_description'] ?? error);
    final expectedState = await AppLocalStorage().read('oidc.state');
    if (expectedState != callbackUri.queryParameters['state']) throw StateError('Invalid OIDC state');
    final verifier = await AppLocalStorage().read('oidc.code_verifier');
    final expectedNonce = await AppLocalStorage().read('oidc.nonce');
    final tenantConfig = await tenantConfigRepository.readCached();
    final code = callbackUri.queryParameters['code'];
    if (tenantConfig == null) throw StateError('Tenant configuration is missing; reload the login page');
    if (verifier is! String || code == null || code.isEmpty) throw StateError('OIDC authorization code is missing');

    final response = await _oidcClient.post<dynamic>(
      '$authIssuer/oauth/token',
      data: {
        'grant_type': 'authorization_code',
        'client_id': tenantConfig.clientId,
        'redirect_uri': tenantConfig.redirectUri,
        'code': code,
        'code_verifier': verifier,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    final token = Map<String, dynamic>.from(response.data as Map);
    final accessToken = token['access_token'] as String;
    final profileResponse = await _oidcClient.get<dynamic>(
      '$authIssuer/oauth/me',
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    final profile = Map<String, dynamic>.from(profileResponse.data as Map);
    final claims = _decodeJwtPayload(accessToken);
    if (expectedNonce is String && expectedNonce.isNotEmpty) {
      final idToken = token['id_token']?.toString();
      if (idToken == null || _decodeJwtPayload(idToken)['nonce'] != expectedNonce) {
        throw StateError('Invalid OIDC nonce');
      }
    }
    await AppLocalStorage().remove('oidc.code_verifier');
    await AppLocalStorage().remove('oidc.state');
    await AppLocalStorage().remove('oidc.nonce');
    return LoginResponse(
      accessToken: accessToken,
      refreshToken: token['refresh_token']?.toString(),
      expiresIn: token['expires_in']?.toString(),
      tenantId: claims['tenant_id']?.toString(),
      applicationId: claims['app_id']?.toString(),
      user: AuthUser(
        id: (profile['sub'] ?? claims['sub']).toString(),
        email: (profile['email'] ?? '').toString(),
        username: (profile['email'] ?? claims['sub'] ?? '').toString(),
        fullName: profile['name']?.toString(),
      ),
    );
  }

  Map<String, dynamic> _decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw StateError('Central auth returned an invalid access token');
    return Map<String, dynamic>.from(jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map);
  }

  Future<ApiOperationResponse<LoginResponse>> authRegister(
      LoginRequest request) async {
    try {
      log.info(
        'Service calling repository.authRegister with params: request',
      );

      final response = await repository.authRegister(request);

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AuthService.authRegister: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }

  Future<ApiOperationResponse<LoginResponse?>> authLogout() async {
    try {
      log.info(
        'Service calling repository.authLogout with params: {}',
      );

      final response = await repository.authLogout();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AuthService.authLogout: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }

  Future<ApiOperationResponse<LoginResponse>> authRefresh() async {
    try {
      log.info(
        'Service calling repository.authRefresh with params: {}',
      );

      final response = await repository.authRefresh();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AuthService.authRefresh: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
}
