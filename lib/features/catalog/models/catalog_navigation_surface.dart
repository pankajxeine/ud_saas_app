import '../utils/utils.dart';

class CatalogNavigationSurface {
  final String surfaceId;
  final String surfaceCode;
  final bool isVisible;

  const CatalogNavigationSurface({
    required this.surfaceId,
    required this.surfaceCode,
    this.isVisible = true,
  });

  factory CatalogNavigationSurface.fromJson(JsonMap j) =>
      CatalogNavigationSurface(
        surfaceId: readString(j, 'surface_id', 'surfaceId'),
        surfaceCode: readString(j, 'surface_code', 'surfaceCode'),
        isVisible: readBool(j, 'is_visible'),
      );

  JsonMap toJson() => {
    'surface_id': surfaceId,
    'surface_code': surfaceCode,
    'is_visible': isVisible,
  };
}
