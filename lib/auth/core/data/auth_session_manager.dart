import 'package:dio/dio.dart';

import '../config/auth_config.dart';
import '../models/auth_session.dart';
import '../contracts/token_storage.dart';

class AuthSessionManager {
  AuthSessionManager({
    required AuthConfig config,
    required Dio dio,
    required TokenStorage storage,
    this.refreshWindow = const Duration(seconds: 60),
  }) : _config = config,
       _dio = dio,
       _storage = storage;

  final AuthConfig _config;
  final Dio _dio;
  final TokenStorage _storage;

  final Duration refreshWindow;

  Future<AuthSession>? _refreshInFlight;
  int _sessionRevision = 0;

  /// Current stored session.
  Future<AuthSession?> readSession() {
    return _storage.read();
  }

  /// Persist a newly authenticated session.
  ///
  /// Incrementing the revision prevents an older refresh operation
  /// from overwriting this newly authenticated session.
  Future<void> saveSession(AuthSession session) async {
    _sessionRevision++;
    await _storage.save(session);
  }

  /// Restore an existing session and refresh it when necessary.
  Future<AuthSession?> restoreSession() async {
    final session = await _storage.read();

    if (session == null) return null;

    if (!session.isExpiringSoon(window: refreshWindow)) {
      return session;
    }

    final refreshToken = session.refreshToken;

    if (refreshToken == null || refreshToken.isEmpty) {
      if (session.isExpired) {
        await clearSession();
        return null;
      }

      return session;
    }

    try {
      return await refreshSession();
    } on DioException catch (error) {
      if (_isInvalidRefreshToken(error)) {
        await clearSession();
        return null;
      }

      // Preserve a still-valid session during temporary network/server
      // failures. Do not silently log out the user.
      if (!session.isExpired) return session;

      rethrow;
    }
  }

  /// Refresh the current session.
  ///
  /// Concurrent callers share the same refresh request.
  Future<AuthSession> refreshSession() {
    final pending = _refreshInFlight;

    if (pending != null) {
      return pending;
    }

    final revision = _sessionRevision;

    late final Future<AuthSession> operation;

    operation = _refreshSessionInternal(revision).whenComplete(() {
      if (identical(_refreshInFlight, operation)) {
        _refreshInFlight = null;
      }
    });

    _refreshInFlight = operation;

    return operation;
  }

  Future<AuthSession> _refreshSessionInternal(int revision) async {
    final oldSession = await _storage.read();

    if (oldSession == null ||
        oldSession.refreshToken == null ||
        oldSession.refreshToken!.isEmpty) {
      throw StateError('No refresh token available.');
    }

    final response = await _dio.postUri(
      _config.endpoint(_config.tokenPath),
      data: {
        'grant_type': 'refresh_token',
        'client_id': _config.clientId,
        'refresh_token': oldSession.refreshToken,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final responseData = Map<String, dynamic>.from(response.data as Map);

    final newSession = AuthSession.fromTokenResponse(
      responseData,
      previousSession: oldSession,
    );

    if (newSession.isExpired) {
      throw const FormatException(
        'Refresh response contains missing or invalid expires_in.',
      );
    }

    // Do not allow an in-flight refresh to overwrite a newer login
    // or logout operation.
    if (revision != _sessionRevision) {
      throw StateError('Session changed while token refresh was running.');
    }

    await _storage.save(newSession);

    return newSession;
  }

  /// Clear the stored session.
  Future<void> clearSession() async {
    _sessionRevision++;
    await _storage.clear();
  }

  /// Whether the current session is authenticated and usable.
  Future<bool> isAuthenticated() async {
    final session = await restoreSession();
    return session != null && !session.isExpired;
  }

  bool _isInvalidRefreshToken(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (statusCode != 400 && statusCode != 401) {
      return false;
    }

    if (data is! Map) return false;

    return data['error']?.toString() == 'invalid_grant';
  }
}
