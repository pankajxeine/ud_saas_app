import '../utils/utils.dart';

class CatalogModule {
  final String moduleId;
  final String applicationId;
  final String? categoryId;

  final String moduleCode;
  final String name;
  final String? description;
  final String? icon;

  final bool isCore;
  final bool isActive;
  final int sortOrder;

  // Dynamic associations
  final List<JsonMap> features;
  final JsonMap? navigation;
  final JsonMap? metadata;
  final JsonMap? application;
  final JsonMap? category;

  const CatalogModule({
    required this.moduleId,
    required this.applicationId,
    this.categoryId,
    required this.moduleCode,
    required this.name,
    this.description,
    this.icon,
    this.isCore = false,
    this.isActive = true,
    this.sortOrder = 0,
    this.features = const [],
    this.navigation,
    this.metadata,
    this.application,
    this.category,
  });

  factory CatalogModule.fromJson(JsonMap json) {
    return CatalogModule(
      moduleId: _string(json['module_id'] ?? json['moduleId']),
      applicationId: _string(json['application_id'] ?? json['applicationId']),
      categoryId: _nullableString(json['category_id'] ?? json['categoryId']),
      moduleCode: _string(json['module_code'] ?? json['moduleCode']),
      name: _string(json['name']),
      description: _nullableString(json['description']),
      icon: _nullableString(json['icon']),
      isCore: _bool(json['is_core'] ?? json['isCore'], false),
      isActive: _bool(json['is_active'] ?? json['isActive'], true),
      sortOrder: _int(json['sort_order'] ?? json['sortOrder'], 0),

      features: _mapList(
        json['features'] ?? json['catalog_feature'] ?? json['catalogFeature'],
      ),

      navigation: _map(
        json['navigation'] ??
            json['catalog_module_navigation'] ??
            json['catalogModuleNavigation'],
      ),

      metadata: _map(
        json['metadata'] ?? json['meta_module'] ?? json['metaModule'],
      ),

      application: _map(
        json['application'] ??
            json['catalog_application'] ??
            json['catalogApplication'],
      ),

      category: _map(
        json['category'] ??
            json['catalog_module_category'] ??
            json['catalogModuleCategory'],
      ),
    );
  }

  JsonMap toJson() {
    return {
      'module_id': moduleId,
      'application_id': applicationId,
      'category_id': categoryId,
      'module_code': moduleCode,
      'name': name,
      'description': description,
      'icon': icon,
      'is_core': isCore,
      'is_active': isActive,
      'sort_order': sortOrder,
      'features': features,
      'navigation': navigation,
      'metadata': metadata,
      'application': application,
      'category': category,
    };
  }

  static String _string(dynamic value) {
    return value?.toString() ?? '';
  }

  static String? _nullableString(dynamic value) {
    return value?.toString();
  }

  static bool _bool(dynamic value, bool fallback) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is num) return value != 0;

    return value.toString().toLowerCase() == 'true' || value.toString() == '1';
  }

  static int _int(dynamic value, int fallback) {
    if (value == null) return fallback;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? fallback;
  }

  static JsonMap? _map(dynamic value) {
    if (value == null) return null;

    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  static List<JsonMap> _mapList(dynamic value) {
    if (value is! List) return const [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
