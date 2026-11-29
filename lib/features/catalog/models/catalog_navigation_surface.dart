import '../utils/utils.dart';

class CatalogNavigationSurface {
  final String surfaceId;
  final String surfaceCode;
  final String name;
  final String? description;
  final bool isActive;
  final int sortOrder;

  const CatalogNavigationSurface({
    required this.surfaceId,
    required this.surfaceCode,
    required this.name,
    this.description,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory CatalogNavigationSurface.fromJson(JsonMap j) =>
      CatalogNavigationSurface(
        surfaceId: readString(j, 'surface_id', 'surfaceId'),
        surfaceCode: readString(j, 'surface_code', 'surfaceCode'),
        name: readString(j, 'name'),
        description: readString(j, 'description'),
        isActive: readBool(j, 'is_active'),
        sortOrder: readInt(j, 'sort_order'),
      );

  JsonMap toJson() => {
    'surface_id': surfaceId,
    'surface_code': surfaceCode,
    'name': name,
    'description': description,
    'is_active': isActive,
    'sort_order': sortOrder,
  };
}
