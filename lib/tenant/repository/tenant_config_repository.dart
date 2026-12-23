import '../../core/api/rest_api.dart';
import '../../core/database/local_cache_service.dart';
import '../model/tenant_config.dart';

/// Loads and persists tenant configuration used to start OIDC login.
class TenantConfigRepository {
  TenantConfigRepository({required this.authBaseUrl, required this.cache});

  final String authBaseUrl;
  final LocalCacheService cache;
  final RestApi api = RestApi.global();

  final Map<String, TenantConfig> _memoryConfigs = {};
  final Map<String, Future<TenantConfig>> _pendingLoads = {};

  Future<TenantConfig?> readCached({String? domain}) async {
    final cacheDomain = domain ?? _currentDomain();
    final memoryConfig = _memoryConfigs[cacheDomain];
    if (memoryConfig != null) return memoryConfig;

    final value = await cache.read(_cacheKey(cacheDomain));
    if (value is! Map) return null;

    final config = TenantConfig.fromJson(Map<String, dynamic>.from(value));
    _memoryConfigs[cacheDomain] = config;
    return config;
  }

  /// Loads the tenant configuration once and persists it in the local SQLite
  /// cache for the current domain. A different domain gets a different cache
  /// entry and cannot reuse the previous tenant configuration.
  Future<TenantConfig> load({bool forceRefresh = false}) async {
    final domain = _currentDomain();

    if (!forceRefresh) {
      final memoryConfig = _memoryConfigs[domain];
      if (memoryConfig != null) return memoryConfig;

      final cachedConfig = await readCached(domain: domain);
      if (cachedConfig != null) return cachedConfig;
    }

    final pendingLoad = _pendingLoads[domain];
    if (!forceRefresh && pendingLoad != null) return pendingLoad;

    final request = _fetchAndCache(domain);
    if (!forceRefresh) _pendingLoads[domain] = request;

    try {
      return await request;
    } finally {
      if (identical(_pendingLoads[domain], request)) {
        _pendingLoads.remove(domain);
      }
    }
  }

  Future<TenantConfig> _fetchAndCache(String domain) async {
    try {
      final response = await api.get<dynamic>(
        '${authBaseUrl.replaceAll(RegExp(r'\/$'), '')}/v1/domain',
        headers: <String, String>{'x-domain': domain},
      );
      final config = TenantConfig.fromJson(
        Map<String, dynamic>.from(response as Map),
      );

      await cache.write(_cacheKey(domain), config.toJson());
      _memoryConfigs[domain] = config;
      return config;
    } catch (_) {
      final cached = await readCached(domain: domain);
      if (cached != null) return cached;
      rethrow;
    }
  }

  String _cacheKey(String domain) => 'auth.tenant.config.$domain';

  String _currentDomain() {
    // On Flutter Web, Uri.base is the URL where the application is running.
    // On desktop it can be a file URI, so fall back to the configured base URL.
    final runtimeValue = Uri.base.host.trim().isNotEmpty
        ? Uri.base.host
        : authBaseUrl;
    return _resolveDomain(runtimeValue);
  }

  /// Returns the hostname expected by the auth service's `x-domain` header.
  ///
  /// Examples:
  /// - `http://localhost:3002` -> `localhost`
  /// - `abc.urbandukan.com/login` -> `abc.urbandukan.com`
  String _resolveDomain(String value) {
    final uri = Uri.parse(value.contains('://') ? value : 'https://$value');

    final host = uri.host.trim().toLowerCase();

    return host.isEmpty ? 'localhost' : host;
  }
}
