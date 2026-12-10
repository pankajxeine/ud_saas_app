import '../utils/utils.dart';
import 'catalog_module.dart';

class CatalogModuleCategory {
  final String categoryId;
  final String applicationId;
  final String categoryCode;
  final String name;
  final String? description;
  final String? icon;
  final bool isActive;
  final int sortOrder;

  final List<CatalogModule> catalogModule;

  final JsonMap? responseData;

  const CatalogModuleCategory({
    required this.categoryId,
    required this.applicationId,
    required this.categoryCode,
    required this.name,
    this.description,
    this.icon,
    this.isActive = true,
    this.sortOrder = 0,
    this.catalogModule = const [],
    this.responseData = const {},
  });

  factory CatalogModuleCategory.fromJson(JsonMap j) {
    final modulesJson = j['catalog_module'] ?? j['catalogModule'];

    return CatalogModuleCategory(
      categoryId: readString(j, 'category_id', 'categoryId'),
      applicationId: readString(j, 'application_id', 'applicationId'),
      categoryCode: readString(j, 'category_code', 'categoryCode'),
      name: readString(j, 'name'),
      description: readString(j, 'description'),
      icon: readString(j, 'icon'),
      isActive: readBool(j, 'is_active'),
      sortOrder: readInt(j, 'sort_order'),
      catalogModule: modulesJson is List
          ? modulesJson
                .whereType<Map>()
                .map(
                  (item) =>
                      CatalogModule.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      responseData: Map<String, dynamic>.from(j),
    );
  }

  JsonMap toJson() => {
    'category_id': categoryId,
    'application_id': applicationId,
    'category_code': categoryCode,
    'name': name,
    'description': description,
    'icon': icon,
    'is_active': isActive,
    'sort_order': sortOrder,
    'catalog_module': catalogModule.map((e) => e.toJson()).toList(),
  };
}
