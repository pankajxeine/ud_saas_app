import '../../../core/api/rest_api.dart';
import '../../../core/api/api_parser.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/database/reference_cache_service.dart';

import '../models/catalog_application.dart';
import '../models/catalog_category.dart';
import '../models/catalog_module.dart';
import '../models/catalog_feature.dart';
import '../models/catalog_navigation.dart';
import '../models/catalog_navigation_surface.dart';

import '../catalog_endpoints.dart';
import '../repository/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final RestApi api;
  final ReferenceCacheService? referenceCache;

  final log = AppLogger.getLogger('CatalogRepositoryImpl');

  CatalogRepositoryImpl({
    required String baseUrl,
    Map<String, String> headers = const {},
    this.referenceCache,
  }) : api = RestApi.global() {
    log.info('CatalogRepositoryImpl initialized using global RestApi');
  }

  String _referenceKey(String resource) =>
      referenceCache?.key(resource: resource) ?? resource;

  Future<T> _cached<T>({
    required String resource,
    required Future<T> Function() load,
    required Object? Function(T) encode,
    required T Function(Object?) decode,
  }) async {
    final cache = referenceCache;

    if (cache == null) {
      log.debug('Cache unavailable. Fetching resource: {}', [resource]);

      try {
        return await load();
      } catch (error, stack) {
        log.error('Failed to load resource: $resource', [error, stack]);
        rethrow;
      }
    }

    log.debug('Loading cached resource: {}', [resource]);

    try {
      final result = await cache.getOrFetch(
        key: _referenceKey(resource),
        load: () async {
          log.debug('Cache miss. Fetching API resource: {}', [resource]);
          return load();
        },
        encode: encode,
        decode: decode,
      );

      log.debug('Resource loaded successfully: {}', [resource]);

      return result;
    } catch (error, stack) {
      log.error('Failed to load cached resource: $resource', [error, stack]);
      rethrow;
    }
  }

  List<Map<String, dynamic>> _jsonList<T>(
    List<T> values,
    Map<String, dynamic> Function(T) toJson,
  ) => values.map(toJson).toList();

  Future<void> _invalidate(String resource) async {
    final cache = referenceCache;
    if (cache != null) await cache.invalidate(_referenceKey(resource));
  }

  Future<void> _invalidatePrefix(String resourcePrefix) async {
    final cache = referenceCache;
    if (cache != null) {
      await cache.invalidateResource(resourcePrefix: resourcePrefix);
    }
  }

  // ============================================================
  // COMMON RESPONSE HANDLING
  // ============================================================

  dynamic _unwrap(dynamic response) {
    if (response == null) return null;

    if (response is Map) {
      final json = Map<String, dynamic>.from(response);

      if (json.containsKey('status')) {
        if (json['status'] == false) {
          throw Exception(
            json['message']?.toString() ?? 'API operation failed',
          );
        }

        if (json.containsKey('body')) {
          return json['body'];
        }
      }

      if (json.containsKey('data')) {
        return json['data'];
      }
    }

    return response;
  }

  List<T> _parseList<T>(
    dynamic response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final data = _unwrap(response);
    return ApiParser.parseList<T>(data, fromJson);
  }

  T _parseObject<T>(
    dynamic response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final data = _unwrap(response);

    if (data == null) {
      throw Exception('API returned an empty response');
    }

    if (data is List) {
      if (data.isEmpty) {
        throw Exception('API returned an empty result');
      }

      return fromJson(Map<String, dynamic>.from(data.first as Map));
    }

    if (data is! Map) {
      throw FormatException(
        'Expected an object but received ${data.runtimeType}',
      );
    }

    return fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> _delete(String endpoint) async {
    final response = await api.delete<dynamic>(endpoint);
    _unwrap(response);
  }

  // ============================================================
  // APPLICATION
  // ============================================================

  @override
  Future<List<CatalogApplication>> applications() async {
    log.info('Fetching catalog applications');

    try {
      final result = await _cached<List<CatalogApplication>>(
        resource: 'applications',
        load: () async {
          log.debug('Calling API endpoint: {}', [
            CatalogEndpoints.applicationList(),
          ]);

          final response = await api.get<dynamic>(
            CatalogEndpoints.applicationList(),
          );

          final applications = _parseList(
            response,
            CatalogApplication.fromJson,
          );

          log.info('Catalog applications fetched successfully. Count: {}', [
            applications.length,
          ]);

          return applications;
        },
        encode: (value) => _jsonList(value, (e) => e.toJson()),
        decode: (value) => (value as List)
            .whereType<Map>()
            .map(
              (e) => CatalogApplication.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
      );

      return result;
    } catch (error, stack) {
      log.error('Unable to fetch catalog applications', [error, stack]);
      rethrow;
    }
  }

  @override
  Future<CatalogApplication> applicationById(String id) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.applicationById(id),
    );

    return _parseObject(response, CatalogApplication.fromJson);
  }

  @override
  Future<CatalogApplication> saveApplication(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.application, body: data)
        : await api.put<dynamic>(
            CatalogEndpoints.applicationPut(id),
            body: data,
          );

    final result = _parseObject(response, CatalogApplication.fromJson);
    await _invalidate('applications');
    return result;
  }

  @override
  Future<void> deleteApplication(String id) async {
    await _delete(CatalogEndpoints.applicationDelete(id));
    await _invalidate('applications');
  }

  // ============================================================
  // MODULE CATEGORY
  // ============================================================

  @override
  Future<List<CatalogModuleCategory>> categories({
    String? applicationId,
  }) async {
    final scope = applicationId ?? 'all';
    return _cached(
      resource: 'categories:$scope',
      load: () async => _parseList(
        await api.get<dynamic>(
          CatalogEndpoints.categoryList(applicationId: applicationId),
        ),
        CatalogModuleCategory.fromJson,
      ),
      encode: (value) => _jsonList(value, (e) => e.toJson()),
      decode: (value) => (value as List)
          .whereType<Map>()
          .map(
            (e) => CatalogModuleCategory.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }

  @override
  Future<CatalogModuleCategory> categoryById(String id) async {
    final response = await api.get<dynamic>(CatalogEndpoints.categoryById(id));

    final result = _parseObject(response, CatalogModuleCategory.fromJson);
    await _invalidate('categories:${result.applicationId}');
    return result;
  }

  @override
  Future<CatalogModuleCategory> saveCategory(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.moduleCategory, body: data)
        : await api.put<dynamic>(CatalogEndpoints.categoryPut(id), body: data);

    final result = _parseObject(response, CatalogModuleCategory.fromJson);
    await _invalidate('categories:${result.applicationId}');
    return result;
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _delete(CatalogEndpoints.categoryDelete(id));
    await _invalidatePrefix('categories:');
  }

  // ============================================================
  // MODULE
  // ============================================================

  @override
  Future<List<CatalogModule>> modules({
    String? applicationId,
    String? categoryId,
  }) async {
    if (applicationId == null || applicationId.isEmpty) {
      throw ArgumentError(
        'applicationId is required to fetch application modules',
      );
    }

    return _cached(
      resource: 'modules:$applicationId:${categoryId ?? 'all'}',
      load: () async => _parseList(
        await api.get<dynamic>(
          CatalogEndpoints.moduleList(
            applicationId: applicationId,
            categoryId: categoryId,
          ),
        ),
        CatalogModule.fromJson,
      ),
      encode: (value) => _jsonList(value, (e) => e.toJson()),
      decode: (value) => (value as List)
          .whereType<Map>()
          .map((e) => CatalogModule.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  @override
  Future<CatalogModule> moduleById(String id) async {
    final response = await api.get<dynamic>(CatalogEndpoints.moduleById(id));

    final result = _parseObject(response, CatalogModule.fromJson);
    await _invalidate('modules:${result.applicationId}:all');
    return result;
  }

  @override
  Future<CatalogModule> saveModule(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.module, body: data)
        : await api.put<dynamic>(CatalogEndpoints.modulePut(id), body: data);

    final result = _parseObject(response, CatalogModule.fromJson);
    await _invalidate('modules:${result.applicationId}:all');
    return result;
  }

  @override
  Future<void> deleteModule(String id) async {
    await _delete(CatalogEndpoints.moduleDelete(id));
    await _invalidatePrefix('modules:');
  }

  // ============================================================
  // MODULE NAVIGATION
  // ============================================================

  @override
  Future<List<CatalogNavigation>> navigation({required String moduleId}) async {
    return _cached(
      resource: 'navigation:$moduleId',
      load: () async => _parseList(
        await api.get<dynamic>(
          CatalogEndpoints.navigationList(moduleId: moduleId),
        ),
        CatalogNavigation.fromJson,
      ),
      encode: (value) => _jsonList(value, (e) => e.toJson()),
      decode: (value) => (value as List)
          .whereType<Map>()
          .map((e) => CatalogNavigation.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  @override
  Future<CatalogNavigation> navigationById(String id) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.navigationById(id),
    );

    final result = _parseObject(response, CatalogNavigation.fromJson);
    await _invalidate('navigation:${result.moduleId}');
    return result;
  }

  @override
  Future<CatalogNavigation> saveNavigation(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.moduleNavigation, body: data)
        : await api.put<dynamic>(
            CatalogEndpoints.navigationPut(id),
            body: data,
          );

    final result = _parseObject(response, CatalogNavigation.fromJson);
    await _invalidate('navigation:${result.moduleId}');
    return result;
  }

  @override
  Future<void> deleteNavigation(String id) async {
    await _delete(CatalogEndpoints.navigationDelete(id));
    await _invalidatePrefix('navigation:');
  }

  // ============================================================
  // NAVIGATION SURFACES
  // ============================================================

  @override
  Future<List<CatalogNavigationSurface>> navigationSurfaces() async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.navigationSurfaceList(),
    );

    return _parseList(response, CatalogNavigationSurface.fromJson);
  }

  // ============================================================
  // MODULE FEATURES
  // ============================================================

  @override
  Future<void> saveModuleFeatures(
    String moduleId,
    List<CatalogFeature> features,
  ) async {
    final response = await api.put<dynamic>(
      CatalogEndpoints.modulePut(moduleId),
      body: {'features': features.map((feature) => feature.toJson()).toList()},
    );

    _unwrap(response);
  }
}
