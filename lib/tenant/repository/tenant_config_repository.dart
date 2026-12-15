import 'package:dio/dio.dart';
import '../../core/database/local_cache_service.dart';
import '../model/tenant_config.dart';

/// Loads and persists tenant configuration used to start OIDC login.
class TenantConfigRepository {
  TenantConfigRepository({required this.authBaseUrl, required this.cache});

  final String authBaseUrl;
  final LocalCacheService cache;
  static const _cacheKey = 'auth.tenant.config';

  Future<TenantConfig?> readCached() async {
    final value = await cache.read(_cacheKey);
    if (value is! Map) return null;
    return TenantConfig.fromJson(Map<String, dynamic>.from(value));
  }

  Future<TenantConfig> load() async {
    try {
      final response = await Dio().get<dynamic>(
        '${authBaseUrl.replaceAll(RegExp(r'\/$'), '')}/v1/demo/config',
      );
      final config = TenantConfig.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
      await cache.write(_cacheKey, config.toJson());
      return config;
    } catch (_) {
      final cached = await readCached();
      if (cached != null) return cached;
      rethrow;
    }
  }
}
