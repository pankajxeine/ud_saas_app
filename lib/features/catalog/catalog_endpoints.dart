import 'package:ud_sass_app/core/utils/api_query_builder.dart';

class CatalogEndpoints {
  CatalogEndpoints._();

  // ==================================================
  // Base endpoints
  // ==================================================

  static const String application = '/application';
  static const String module = '/module';
  static const String moduleCategory = '/module_category';
  static const String moduleNavigation = '/module_navigation';
  static const String navigationSurface = '/navigation_surface';

  // ==================================================
  // Field definitions
  // ==================================================

  static const List<String> applicationFields = [
    'application_id',
    'record_code',
    'name',
    'description',
    'industry_code',
    'base_domain',
    'is_active',
  ];

  static const List<String> moduleFields = [
    'module_id',
    'application_id',
    'category_id',
    'module_code',
    'name',
    'description',
    'icon',
    'is_core',
    'is_active',
    'sort_order',
  ];

  static const List<String> categoryFields = [
    'category_id',
    'application_id',
    'category_code',
    'name',
    'description',
    'icon',
    'sort_order',
    'is_active',
  ];

  static const List<String> navigationFields = [
    'navigation_id',
    'application_id',
    'module_id',
    'navigation_code',
    'label',
    'localization_key',
    'path',
    'page_type',
    'icon',
    'section_code',
    'parent_navigation_id',
    'sort_order',
    'is_enabled',
    'requires_auth',
  ];

  static const List<String> surfaceFields = [
    'navigation_surface_id',
    'surface_code',
    'is_visible',
  ];

  static const List<String> featureFields = [
    'feature_id',
    'feature_code',
    'name',
    'description',
    'kind',
    'unit',
    // 'defualt_value',
    'reset_period',
    // 'eforcement',
    // 'overage_allowed',
    'is_active',
  ];

  // static const List<String> dependencyFields = [
  //   'dependency_id',
  //   'module_id',
  //   'dependency_module_id',
  //   'dependency_type',
  // ];

  static const List<String> metadataFields = [
    'module_id',
    'schema_name',
    'table_name',
    'current_version',
    'api_base_path',
  ];

  // ==================================================
  // Association fields
  // ==================================================

  static const List<String> applicationAssociationFields = [
    'application_id',
    'record_code',
    'name',
  ];

  static const List<String> categoryAssociationFields = [
    'category_id',
    'category_code',
    'name',
  ];

  static const List<String> moduleAssociationFields = [
    'module_id',
    'module_code',
    'name',
  ];

  // ==================================================
  // Generic URL builders
  // ==================================================

  static String get(
    String path, {
    int page = 1,
    int limit = 20,
    required List<String> fields,
    Map<String, dynamic>? filters,
    AssociationFields? associations,
  }) {
    return ApiEndpointBuilder.get(
      path,
      page: page,
      limit: limit,
      fields: fields,
      filters: filters,
      associations: associations,
    );
  }

  static String getById(
    String path,
    String id, {
    required List<String> fields,
    AssociationFields? associations,
  }) {
    return ApiEndpointBuilder.getById(
      path,
      id,
      fields: fields,
      associations: associations,
    );
  }

  static String put(String path, String id) => ApiEndpointBuilder.put(path, id);

  static String delete(String path, String id) =>
      ApiEndpointBuilder.delete(path, id);

  static String post(String path) => ApiEndpointBuilder.post(path);
  // ==================================================
  // Internal URL helpers
  // ==================================================

  // ==================================================
  // APPLICATION
  // ==================================================

  static String applicationList({
    int page = 1,
    int limit = 20,
    List<String>? fields,
  }) {
    return get(
      application,
      page: page,
      limit: limit,
      fields: fields ?? applicationFields,
    );
  }

  static String applicationById(
    String id, {
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return getById(
      application,
      id,
      fields: fields ?? applicationFields,
      associations:
          associations ??
          {
            'catalogModule': AssociationConfig(fields: moduleFields),
            'catalogModuleCategory': AssociationConfig(fields: categoryFields),
          },
    );
  }

  static String applicationPut(String id) => put(application, id);

  static String applicationDelete(String id) => delete(application, id);

  static String applicationPost() => post(application);

  // ==================================================
  // MODULE
  // ==================================================

  static String moduleList({
    required String applicationId,
    String? categoryId,
    int page = 1,
    int limit = 20,
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return get(
      module,
      page: page,
      limit: limit,
      fields: fields ?? moduleFields,
      associations:
          associations ??
          {
            'application': AssociationConfig(
              fields: applicationAssociationFields,
            ),
            'category': AssociationConfig(fields: categoryAssociationFields),
          },
      filters: {
        'application_id': applicationId,
        if (categoryId != null && categoryId.isNotEmpty)
          'category_id': categoryId,
      },
    );
  }

  static String moduleById(
    String id, {
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return getById(
      module,
      id,
      fields: fields ?? moduleFields,
      associations:
          associations ??
          {
            'application': AssociationConfig(
              fields: applicationAssociationFields,
            ),
            'category': AssociationConfig(fields: categoryAssociationFields),
            'catalogFeature': AssociationConfig(fields: featureFields),
            // 'catalogModuleDependency': [],
            'catalogModuleNavigation': AssociationConfig(
              fields: navigationFields,
              associations: {
                'catalogNavigationSurface': AssociationConfig(
                  fields: CatalogEndpoints.surfaceFields,
                ),
              },
            ),
            'metadataModule': AssociationConfig(fields: metadataFields),
          },
    );
  }

  static String modulePut(String id) => put(module, id);

  static String moduleDelete(String id) => delete(module, id);

  static String modulePost() => post(module);

  // ==================================================
  // CATEGORY
  // ==================================================

  static String categoryList({
    String? applicationId,
    int page = 1,
    int limit = 20,
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return get(
      moduleCategory,
      page: page,
      limit: limit,
      fields: fields ?? categoryFields,
      associations: associations,
      filters: {
        if (applicationId != null && applicationId.isNotEmpty)
          'application_id': applicationId,
      },
    );
  }

  static String categoryById(
    String id, {
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return getById(
      moduleCategory,
      id,
      fields: fields ?? categoryFields,
      associations:
          associations ??
          {'catalogModule': AssociationConfig(fields: moduleFields)},
    );
  }

  static String categoryPut(String id) => put(moduleCategory, id);

  static String categoryDelete(String id) => delete(moduleCategory, id);

  static String categoryPost() => post(moduleCategory);

  // ==================================================
  // NAVIGATION
  // ==================================================

  static String navigationList({
    String? applicationId,
    String? moduleId,
    int page = 1,
    int limit = 20,
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return get(
      moduleNavigation,
      page: page,
      limit: limit,
      fields: fields ?? navigationFields,
      associations: associations,
      filters: {
        if (applicationId != null && applicationId.isNotEmpty)
          'application_id': applicationId,
        if (moduleId != null && moduleId.isNotEmpty) 'module_id': moduleId,
      },
    );
  }

  static String navigationById(
    String id, {
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return getById(
      moduleNavigation,
      id,
      fields: fields ?? navigationFields,
      associations: associations,
    );
  }

  static String navigationPut(String id) => put(moduleNavigation, id);

  static String navigationDelete(String id) => delete(moduleNavigation, id);

  static String navigationPost() => post(moduleNavigation);

  // ==================================================
  // NAVIGATION SURFACE
  // ==================================================

  static String navigationSurfaceList({
    String? navigationId,
    int page = 1,
    int limit = 20,
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return get(
      navigationSurface,
      page: page,
      limit: limit,
      fields: fields ?? surfaceFields,
      associations: associations,
      filters: {
        if (navigationId != null && navigationId.isNotEmpty)
          'navigation_id': navigationId,
      },
    );
  }

  static String navigationSurfaceById(
    String id, {
    List<String>? fields,
    AssociationFields? associations,
  }) {
    return getById(
      navigationSurface,
      id,
      fields: fields ?? surfaceFields,
      associations: associations,
    );
  }

  static String navigationSurfacePut(String id) => put(navigationSurface, id);

  static String navigationSurfaceDelete(String id) =>
      delete(navigationSurface, id);

  static String navigationSurfacePost() => post(navigationSurface);
}
