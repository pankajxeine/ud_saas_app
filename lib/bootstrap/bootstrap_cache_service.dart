import '../core/database/cache_key_builder.dart';
import '../core/database/local_cache_service.dart';
import '../features/catalog/models/catalog_application.dart';
import '../features/catalog/models/catalog_category.dart';
import '../features/catalog/models/catalog_module.dart';
import '../features/catalog/models/catalog_navigation.dart';

/// Persistent cache for application bootstrap and reference data.
class BootstrapCacheService {
  final LocalCacheService cache;
  final String userId;
  final String tenantId;

  BootstrapCacheService(
    this.cache, {
    this.userId = 'anonymous',
    this.tenantId = 'default',
  });

  String _key(String resource) => CacheKeyBuilder.scoped(
    userId: userId,
    tenantId: tenantId,
    feature: 'reference',
    resource: resource,
  );

  Future<void> writeApplications(List<CatalogApplication> value) =>
      cache.write(_key('applications'), value.map((e) => e.toJson()).toList());

  Future<List<CatalogApplication>> readApplications() =>
      _readList('applications', CatalogApplication.fromJson);

  Future<void> writeSelectedApplicationId(String id) =>
      cache.write(_key('selected_application'), id);

  Future<String?> readSelectedApplicationId() async =>
      (await cache.read(_key('selected_application'))) as String?;

  Future<void> writeModules(String applicationId, List<CatalogModule> value) =>
      cache.write(
        _key('modules:$applicationId:all'),
        value.map((e) => e.toJson()).toList(),
      );

  Future<List<CatalogModule>> readModules(String applicationId) =>
      _readList('modules:$applicationId:all', CatalogModule.fromJson);

  Future<void> writeCategories(
    String applicationId,
    List<CatalogModuleCategory> value,
  ) => cache.write(
    _key('categories:$applicationId'),
    value.map((e) => e.toJson()).toList(),
  );

  Future<List<CatalogModuleCategory>> readCategories(String applicationId) =>
      _readList('categories:$applicationId', CatalogModuleCategory.fromJson);

  Future<void> writeNavigation(
    String moduleId,
    List<CatalogNavigation> value,
  ) => cache.write(
    _key('navigation:$moduleId'),
    value.map((e) => e.toJson()).toList(),
  );

  Future<List<CatalogNavigation>> readNavigation(String moduleId) =>
      _readList('navigation:$moduleId', CatalogNavigation.fromJson);

  Future<List<T>> _readList<T>(
    String resource,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final value = await cache.read(_key(resource));
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> clear() => cache.deleteByPrefix(
    CacheKeyBuilder.scopedPrefix(
      userId: userId,
      tenantId: tenantId,
      feature: 'reference',
    ),
  );
}
