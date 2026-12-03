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

  // Additional application settings
  final String? baseDomain;
  final bool supportsCustomDomain;
  final String tenancyModel;
  final int snapshotTtlSec;
  final int graceDaysDefault;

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
    this.baseDomain,
    this.supportsCustomDomain = false,
    this.tenancyModel = 'pooled',
    this.snapshotTtlSec = 300,
    this.graceDaysDefault = 7,
    this.catalogModuleCategory = const [],
    this.catalogModule = const [],
  });

  factory CatalogApplication.fromJson(Map<String, dynamic> json) {
    return CatalogApplication(
      applicationId: json['application_id'] ?? '',
      applicationCode: json['application_code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      isActive: json['is_active'] ?? true,
      sortOrder: json['sort_order'] ?? 0,

      industry: json['industry'] is Map
          ? Map<String, dynamic>.from(json['industry'])
          : null,

      baseDomain: json['base_domain'],
      supportsCustomDomain: json['supports_custom_domain'] ?? false,
      tenancyModel: json['tenancy_model'] ?? 'pooled',
      snapshotTtlSec: json['snapshot_ttl_sec'] ?? 300,
      graceDaysDefault: json['grace_days_default'] ?? 7,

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
    'base_domain': baseDomain,
    'supports_custom_domain': supportsCustomDomain,
    'tenancy_model': tenancyModel,
    'snapshot_ttl_sec': snapshotTtlSec,
    'grace_days_default': graceDaysDefault,
  };
}
