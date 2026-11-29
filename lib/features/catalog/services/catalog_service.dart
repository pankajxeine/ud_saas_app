import '../../../core/api/rest_api.dart';
import '../../../core/api/api_parser.dart';
import '../../../core/config/app_logger.dart';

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

  final log = AppLogger.getLogger('CatalogRepositoryImpl');

  CatalogRepositoryImpl({
    required String baseUrl,
    Map<String, String> headers = const {},
  }) : api = RestApi(baseUrl: baseUrl, defaultHeaders: headers);
  // CatalogRepositoryImpl({RestApi? api}) : _api = api ?? RestApi.global();

  // ------------------------------------------------------------
  // Endpoints
  // ------------------------------------------------------------

  // static const String _applicationEndpoint = '/application';
  // static const String _moduleEndpoint = '/module';
  // static const String _categoryEndpoint = '/module_category';
  // static const String _navigationEndpoint = '/module_navigation';
  // static const String _surfaceEndpoint = '/navigation_surface';

  // String _moduleById(String id) =>
  //     '$_moduleEndpoint/${Uri.encodeComponent(id)}';

  // String _categoryById(String id) =>
  //     '$_categoryEndpoint/${Uri.encodeComponent(id)}';

  // String _navigationById(String id) =>
  //     '$_navigationEndpoint/${Uri.encodeComponent(id)}';

  // ------------------------------------------------------------
  // Common response handling
  // ------------------------------------------------------------

  dynamic _unwrap(dynamic response) {
    if (response == null) return null;

    if (response is Map) {
      final json = Map<String, dynamic>.from(response);

      // Existing ApiOperationResponse JSON envelope.
      if (json.containsKey('status')) {
        final status = json['status'];

        if (status == false) {
          throw Exception(
            json['message']?.toString() ?? 'API operation failed',
          );
        }

        if (json.containsKey('body')) {
          return json['body'];
        }
      }

      // Common API data envelope.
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
    final response = await api.get<dynamic>(CatalogEndpoints.application);

    return _parseList(response, CatalogApplication.fromJson);
  }

  @override
  Future<CatalogApplication> applicationById(String id) async {
    // No application-by-ID endpoint was specified.
    // Retrieve the collection and find the requested application.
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
            CatalogEndpoints.application,
            body: {...data, 'application_id': id},
          );

    return _parseObject(response, CatalogApplication.fromJson);
  }

  @override
  Future<void> deleteApplication(String id) async {
    // The collection endpoint is used because no application-by-ID
    // endpoint was specified.
    await _delete(CatalogEndpoints.applicationById(id));
  }

  // ============================================================
  // MODULE CATEGORY
  // ============================================================

  @override
  Future<List<CatalogModuleCategory>> categories({
    String? applicationId,
  }) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.categoryEndpoint,
      queryParams: {
        if (applicationId != null && applicationId.isNotEmpty)
          'application_id': applicationId,
      },
    );

    return _parseList(response, CatalogModuleCategory.fromJson);
  }

  @override
  Future<CatalogModuleCategory> categoryById(String id) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.moduleCategoryById(id),
    );

    return _parseObject(response, CatalogModuleCategory.fromJson);
  }

  @override
  Future<CatalogModuleCategory> saveCategory(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.categoryEndpoint, body: data)
        : await api.put<dynamic>(
            CatalogEndpoints.moduleCategoryById(id),
            body: data,
          );

    return _parseObject(response, CatalogModuleCategory.fromJson);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _delete(CatalogEndpoints.moduleCategoryById(id));
  }

  // ============================================================
  // MODULE
  // ============================================================

  @override
  Future<List<CatalogModule>> modules({
    String? applicationId,
    String? categoryId,
  }) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.module,
      queryParams: {
        if (applicationId != null && applicationId.isNotEmpty)
          'application_id': applicationId,
        if (categoryId != null && categoryId.isNotEmpty)
          'category_id': categoryId,
      },
    );

    return _parseList(response, CatalogModule.fromJson);
  }

  @override
  Future<CatalogModule> moduleById(String id) async {
    final response = await api.get<dynamic>(CatalogEndpoints.moduleById(id));

    return _parseObject(response, CatalogModule.fromJson);
  }

  @override
  Future<CatalogModule> saveModule(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(CatalogEndpoints.module, body: data)
        : await api.put<dynamic>(CatalogEndpoints.moduleById(id), body: data);

    return _parseObject(response, CatalogModule.fromJson);
  }

  @override
  Future<void> deleteModule(String id) async {
    await _delete(CatalogEndpoints.moduleById(id));
  }

  // ============================================================
  // MODULE NAVIGATION
  // ============================================================

  @override
  Future<List<CatalogNavigation>> navigation({required String moduleId}) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.navigationEndpoint,
      queryParams: {'module_id': moduleId},
    );

    return _parseList(response, CatalogNavigation.fromJson);
  }

  @override
  Future<CatalogNavigation> navigationById(String id) async {
    final response = await api.get<dynamic>(
      CatalogEndpoints.moduleNavigationById(id),
    );

    return _parseObject(response, CatalogNavigation.fromJson);
  }

  @override
  Future<CatalogNavigation> saveNavigation(
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final response = id == null || id.isEmpty
        ? await api.post<dynamic>(
            CatalogEndpoints.navigationEndpoint,
            body: data,
          )
        : await api.put<dynamic>(
            CatalogEndpoints.moduleNavigationById(id),
            body: data,
          );

    return _parseObject(response, CatalogNavigation.fromJson);
  }

  @override
  Future<void> deleteNavigation(String id) async {
    await _delete(CatalogEndpoints.moduleNavigationById(id));
  }

  // ============================================================
  // NAVIGATION SURFACES
  // ============================================================

  @override
  Future<List<CatalogNavigationSurface>> navigationSurfaces() async {
    final response = await api.get<dynamic>(CatalogEndpoints.surfaceEndpoint);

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
    // There is no separate feature endpoint in the supplied API list.
    // This assumes the module PUT endpoint accepts a "features" property.
    final response = await api.put<dynamic>(
      CatalogEndpoints.moduleById(moduleId),
      body: {'features': features.map((feature) => feature.toJson()).toList()},
    );

    _unwrap(response);
  }
}
