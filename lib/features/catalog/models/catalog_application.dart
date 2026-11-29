import '../utils/utils.dart';
import 'catalog_category.dart';
import 'catalog_module.dart';

class CatalogApplication {
  final String applicationId;
  final String applicationCode;
  final String name;
  final String? description;
  final bool isActive;
  final int sortOrder;
  final Map<String, dynamic>? industry;

  final List<CatalogModuleCategory> catalogModuleCategory;
  final List<CatalogModule> catalogModule;

  const CatalogApplication({
    required this.applicationId,
    required this.applicationCode,
    required this.name,
    this.description,
    this.isActive = true,
    this.sortOrder = 0,
    this.industry,
    this.catalogModuleCategory = const [],
    this.catalogModule = const [],
  });

  factory CatalogApplication.fromJson(Map<String, dynamic> json) {
    return CatalogApplication(
      applicationId: json['application_id'] ?? '',
      applicationCode: json['application_code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],

      industry: json['industry'] is Map
          ? Map<String, dynamic>.from(json['industry'])
          : null,

      catalogModuleCategory:
          (json['catalog_module_category'] as List<dynamic>? ?? [])
              .map(
                (e) => CatalogModuleCategory.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList(),

      catalogModule: (json['catalog_module'] as List<dynamic>? ?? [])
          .map((e) => CatalogModule.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  JsonMap toJson() => {
    'application_id': applicationId,
    'application_code': applicationCode,
    'name': name,
    'description': description,
    'is_active': isActive,
    'sort_order': sortOrder,
  };
}
