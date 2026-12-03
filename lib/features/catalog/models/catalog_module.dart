import '../utils/utils.dart';

class CatalogModule {
  final String moduleId;
  final String applicationId;
  final String? categoryId;
  final String moduleCode;
  final String name;
  final String? description;
  final bool isCore;
  final bool isActive;
  final int sortOrder;
  final JsonMap? responseData;

  const CatalogModule({
    required this.moduleId,
    required this.applicationId,
    this.categoryId,
    required this.moduleCode,
    required this.name,
    this.description,
    this.isCore = false,
    this.isActive = true,
    this.sortOrder = 0,
    this.responseData = const {},
  });

  factory CatalogModule.fromJson(JsonMap j) => CatalogModule(
    moduleId: readString(j, 'module_id', 'moduleId'),
    applicationId: readString(j, 'application_id', 'applicationId'),
    categoryId: readString(j, 'category_id', 'categoryId').isEmpty
        ? null
        : readString(j, 'category_id', 'categoryId'),
    moduleCode: readString(j, 'module_code', 'moduleCode'),
    name: readString(j, 'name'),
    description: readString(j, 'description'),
    isCore: readBool(j, 'is_core', fallback: false),
    isActive: readBool(j, 'is_active'),
    sortOrder: readInt(j, 'sort_order'),
    responseData: Map<String, dynamic>.from(j),
  );

  JsonMap toJson() => {
    'module_id': moduleId,
    'application_id': applicationId,
    'category_id': categoryId,
    'module_code': moduleCode,
    'name': name,
    'description': description,
    'is_core': isCore,
    'is_active': isActive,
    'sort_order': sortOrder,
  };
}
