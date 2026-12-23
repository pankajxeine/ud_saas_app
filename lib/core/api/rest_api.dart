import 'package:dio/dio.dart';

import '../app_api_exception.dart';
import '../config/app_logger.dart';
import '../config/local_storage.dart';

typedef JsonMap = Map<String, dynamic>;
typedef RestDecoder<T> = T Function(dynamic data);
typedef AccessTokenProvider = Future<String?> Function();

const String _domainAppStorageKey = 'app.type';
const String _domainSlugStorageKey = 'app.slug';
const String _tenantIdStorageKey = 'tenantId';

const String _defaultDomainApp = 'crm';
const String _defaultDomainSlug = 'test_cpanel';

enum RestMethod {
  get('GET'),
  post('POST'),
  put('PUT'),
  patch('PATCH'),
  delete('DELETE');

  const RestMethod(this.value);
  final String value;
}

class RestApi {
  static final _log = AppLogger.getLogger('RestApi');
  static RestApi? _global;

  final Dio _dio;
  final AccessTokenProvider? _accessTokenProvider;

  RestApi({
    String? baseUrl,
    Map<String, String> defaultHeaders = const {},
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
    Dio? dio,
    AccessTokenProvider? accessTokenProvider,
  }) : _dio = dio ?? Dio(),
       _accessTokenProvider = accessTokenProvider {
    configure(
      baseUrl: baseUrl,
      defaultHeaders: defaultHeaders,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    );

    _log.debug(
      'RestApi initialized | '
      'baseUrl: ${_dio.options.baseUrl} | '
      'accessTokenProvider configured: ${_accessTokenProvider != null}',
    );
  }

  factory RestApi.global() {
    return _global ??= RestApi();
  }

  static void configureGlobal({
    required String baseUrl,
    Map<String, String> defaultHeaders = const {},
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
    AccessTokenProvider? accessTokenProvider,
    Dio? dio,
  }) {
    _log.debug(
      'Configuring global RestApi | '
      'baseUrl: $baseUrl | '
      'accessTokenProvider: ${accessTokenProvider != null}',
    );

    _global = RestApi(
      baseUrl: baseUrl,
      defaultHeaders: defaultHeaders,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      accessTokenProvider: accessTokenProvider,
      dio: dio,
    );
  }

  void configure({
    String? baseUrl,
    Map<String, String> defaultHeaders = const {},
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
  }) {
    _dio.options
      ..baseUrl = baseUrl ?? _dio.options.baseUrl
      ..connectTimeout = connectTimeout
      ..receiveTimeout = receiveTimeout
      ..headers = {
        Headers.acceptHeader: Headers.jsonContentType,
        Headers.contentTypeHeader: Headers.jsonContentType,
        ...defaultHeaders,
      };

    if (_dio.interceptors.whereType<LogInterceptor>().isEmpty) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: false,
        ),
      );
    }

    _log.debug(
      'RestApi configured | '
      'baseUrl: ${_dio.options.baseUrl} | '
      'connectTimeout: $connectTimeout | '
      'receiveTimeout: $receiveTimeout',
    );
  }

  void setBearerToken(String? token) {
    if (token == null || token.trim().isEmpty) {
      _removeHeader(_dio.options.headers, 'Authorization');
      _log.debug('Manual bearer token removed');
      return;
    }

    _dio.options.headers['Authorization'] = 'Bearer ${token.trim()}';
    _log.debug('Manual bearer token configured');
  }

  void setHeader(String key, String? value) {
    _removeHeader(_dio.options.headers, key);

    if (value != null) {
      _dio.options.headers[key] = value;
    }
  }

  Future<T> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) {
    return request<T>(
      endpointPath: endpoint,
      method: RestMethod.get.value,
      queryParams: queryParams,
      headers: headers,
      decoder: decoder,
    );
  }

  Future<T> post<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) {
    return request<T>(
      endpointPath: endpoint,
      method: RestMethod.post.value,
      body: body,
      queryParams: queryParams,
      headers: headers,
      decoder: decoder,
    );
  }

  Future<T> put<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) {
    return request<T>(
      endpointPath: endpoint,
      method: RestMethod.put.value,
      body: body,
      queryParams: queryParams,
      headers: headers,
      decoder: decoder,
    );
  }

  Future<T> patch<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) {
    return request<T>(
      endpointPath: endpoint,
      method: RestMethod.patch.value,
      body: body,
      queryParams: queryParams,
      headers: headers,
      decoder: decoder,
    );
  }

  Future<T> delete<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) {
    return request<T>(
      endpointPath: endpoint,
      method: RestMethod.delete.value,
      body: body,
      queryParams: queryParams,
      headers: headers,
      decoder: decoder,
    );
  }

  Future<T> request<T>({
    String? endpoint,
    String? endpointPath,
    String method = 'GET',
    Map<String, dynamic>? queryParams,
    dynamic body,
    Map<String, String>? headers,
    RestDecoder<T>? decoder,
  }) async {
    final path = endpointPath ?? endpoint;

    if (path == null || path.trim().isEmpty) {
      throw BadRequestException('Endpoint path is required');
    }

    try {
      final requestHeaders = await _withStoredRequestHeaders(headers);

      _log.debug(
        'REST REQUEST | '
        'method: $method | '
        'url: ${_dio.options.baseUrl}$path | '
        'authorizationPresent: ${_containsHeader(requestHeaders, 'authorization')} | '
        'bearerPresent: ${_hasBearerToken(requestHeaders)} | '
        'app: ${requestHeaders['x-domain-app']} | '
        'tenant: ${requestHeaders['x-domain-slug']}',
      );

      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: queryParams,
        options: Options(method: method, headers: requestHeaders),
      );

      _log.debug(
        'REST RESPONSE | '
        'method: $method | '
        'url: ${response.requestOptions.uri} | '
        'status: ${response.statusCode}',
      );

      final data = response.data;

      if (decoder != null) {
        return decoder(data);
      }

      return data as T;
    } on DioException catch (error, stack) {
      _logDioError(error, stack);

      throw _mapDioException(error);
    }
  }

  Future<Response<T>> requestWithResponse<T>({
    String? endpoint,
    String? endpointPath,
    String method = 'GET',
    Map<String, dynamic>? queryParams,
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final path = endpointPath ?? endpoint;

    if (path == null || path.trim().isEmpty) {
      throw BadRequestException('Endpoint path is required');
    }

    try {
      final requestHeaders = await _withStoredRequestHeaders(headers);

      _log.debug(
        'REST REQUEST WITH RESPONSE | '
        'method: $method | '
        'url: ${_dio.options.baseUrl}$path | '
        'authorizationPresent: ${_containsHeader(requestHeaders, 'authorization')} | '
        'bearerPresent: ${_hasBearerToken(requestHeaders)}',
      );

      final response = await _dio.request<T>(
        path,
        data: body,
        queryParameters: queryParams,
        options: Options(method: method, headers: requestHeaders),
      );

      _log.debug(
        'REST RESPONSE | '
        'url: ${response.requestOptions.uri} | '
        'status: ${response.statusCode}',
      );

      return response;
    } on DioException catch (error, stack) {
      _logDioError(error, stack);

      throw _mapDioException(error);
    }
  }

  Future<Map<String, String>> _withStoredRequestHeaders(
    Map<String, String>? providedHeaders,
  ) async {
    final headers = <String, String>{
      ..._stringHeaders(_dio.options.headers),
      ...?providedHeaders,
    };

    // Application context.
    if (!_containsHeader(headers, 'x-domain-app')) {
      headers['x-domain-app'] = await _readStoredHeaderValue(
        _domainAppStorageKey,
        _defaultDomainApp,
      );
    }

    // Tenant slug.
    if (!_containsHeader(headers, 'x-domain-slug')) {
      headers['x-domain-slug'] = await _readStoredHeaderValue(
        _domainSlugStorageKey,
        _defaultDomainSlug,
      );
    }

    // Tenant ID.
    if (!_containsHeader(headers, 'x-tenant-id')) {
      final tenantId = await _readStoredHeaderValue(_tenantIdStorageKey, '');

      if (tenantId.isNotEmpty) {
        headers['x-tenant-id'] = tenantId;
      }
    }

    _log.debug(
      'Preparing request headers | '
      'app: ${headers['x-domain-app']} | '
      'tenant: ${headers['x-domain-slug']} | '
      'tenantIdPresent: ${_containsHeader(headers, 'x-tenant-id')}',
    );

    // An explicitly supplied request Authorization header takes precedence.
    final hasExplicitAuthorization =
        providedHeaders != null &&
        _containsHeader(providedHeaders, 'authorization');

    if (hasExplicitAuthorization) {
      _log.debug('Using explicitly provided Authorization header');
      return headers;
    }

    // Remove stale default Authorization header.
    _removeHeader(headers, 'authorization');

    if (_accessTokenProvider == null) {
      _log.debug(
        'AccessTokenProvider is NOT configured. '
        'Request will be sent without session bearer token.',
      );
      return headers;
    }

    // Retrieve token from AuthSessionManager.
    try {
      _log.debug('Retrieving access token from authenticated session');

      final token = await _accessTokenProvider.call();

      if (token == null || token.trim().isEmpty) {
        _log.debug('Access token is NULL or EMPTY in authenticated session');
        return headers;
      }

      final normalizedToken = token.trim();

      // Prevent accidentally adding Bearer twice.
      final bearerToken = normalizedToken.startsWith('Bearer ')
          ? normalizedToken
          : 'Bearer $normalizedToken';

      headers['Authorization'] = bearerToken;

      _log.debug(
        'Access token successfully attached | '
        'tokenLength: ${normalizedToken.length} | '
        'bearerPresent: true',
      );
    } catch (error, stack) {
      _log.error('Failed to retrieve access token from AuthSessionManager', [
        error,
        stack,
      ]);
      rethrow;
    }

    return headers;
  }

  void _logDioError(DioException error, StackTrace stack) {
    final statusCode = error.response?.statusCode;

    _log.error(
      'REST REQUEST FAILED | '
      'method: ${error.requestOptions.method} | '
      'url: ${error.requestOptions.uri} | '
      'status: $statusCode | '
      'authorizationPresent: ${_containsHeader(_stringHeaders(error.requestOptions.headers), 'authorization')} | '
      'message: ${_extractMessage(error)}',
      [error, stack],
    );

    if (statusCode == 401) {
      _log.error(
        'CRM returned 401 Unauthorized. '
        'Check token signature, issuer, audience and expiry.',
      );
    }

    if (statusCode == 403) {
      _log.error(
        'CRM returned 403 Forbidden. '
        'Check tenant membership and required permissions.',
      );
    }
  }

  bool _hasBearerToken(Map<String, String> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'authorization') {
        return entry.value.trim().startsWith('Bearer ');
      }
    }

    return false;
  }

  Map<String, String> _stringHeaders(Map<String, dynamic> source) {
    return source.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<String> _readStoredHeaderValue(String key, String fallback) async {
    final storedValue = await AppLocalStorage().read(key);

    if (storedValue is String && storedValue.trim().isNotEmpty) {
      return storedValue.trim();
    }

    return fallback;
  }

  bool _containsHeader(Map<String, String> headers, String name) {
    return headers.keys.any((key) => key.toLowerCase() == name.toLowerCase());
  }

  void _removeHeader(Map<String, dynamic> headers, String name) {
    headers.removeWhere(
      (key, value) => key.toLowerCase() == name.toLowerCase(),
    );
  }

  AppException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _extractMessage(error);

    if (statusCode == 400) {
      return BadRequestException(message);
    }

    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedException(message);
    }

    if (statusCode != null && statusCode >= 400 && statusCode < 500) {
      return ApiBusinessException(message);
    }

    return FetchDataException(message);
  }

  String _extractMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'] ?? data['detail'];

      if (message != null) {
        return message.toString();
      }
    }

    if (data is String && data.trim().isNotEmpty) {
      return data;
    }

    return error.message ?? 'Unable to complete request';
  }
}
