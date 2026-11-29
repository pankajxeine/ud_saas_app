import '../utils/utils.dart';

class CatalogNavigation {
  final String navigationId;
  final String moduleId;
  final String? parentNavigationId;
  final String navigationCode;
  final String name;
  final String label;
  final String? localizationKey;
  final String? path;
  final String pageType;
  final String? icon;
  final String? sectionCode;
  final int sortOrder;
  final bool isEnabled;
  final bool requiresAuth;
  final List<String> surfaceIds;
  final List<CatalogNavigation> children;

  const CatalogNavigation({
    required this.navigationId,
    required this.moduleId,
    this.parentNavigationId,
    required this.navigationCode,
    required this.name,
    required this.label,
    this.localizationKey,
    this.path,
    this.pageType = 'page',
    this.icon,
    this.sectionCode,
    this.sortOrder = 0,
    this.isEnabled = true,
    this.requiresAuth = true,
    this.surfaceIds = const [],
    this.children = const [],
  });

  factory CatalogNavigation.fromJson(JsonMap j) {
    final surfaces = j['surfaces'] ?? j['surface_ids'];
    final children = j['children'];

    return CatalogNavigation(
      navigationId: readString(j, 'navigation_id', 'navigationId'),
      moduleId: readString(j, 'module_id', 'moduleId'),
      parentNavigationId:
          readString(j, 'parent_navigation_id', 'parentNavigationId').isEmpty
          ? null
          : readString(j, 'parent_navigation_id', 'parentNavigationId'),
      navigationCode: readString(j, 'navigation_code', 'navigationCode'),
      name: readString(j, 'name'),
      label: readString(j, 'label').isEmpty
          ? readString(j, 'name')
          : readString(j, 'label'),
      localizationKey: readString(j, 'localization_key').isEmpty
          ? null
          : readString(j, 'localization_key'),
      path: readString(j, 'path').isEmpty ? null : readString(j, 'path'),
      pageType: readString(j, 'page_type').isEmpty
          ? 'page'
          : readString(j, 'page_type'),
      icon: readString(j, 'icon').isEmpty ? null : readString(j, 'icon'),
      sectionCode: readString(j, 'section_code').isEmpty
          ? null
          : readString(j, 'section_code'),
      sortOrder: readInt(j, 'sort_order'),
      isEnabled: readBool(j, 'is_enabled'),
      requiresAuth: readBool(j, 'requires_auth'),
      surfaceIds: surfaces is List
          ? surfaces
                .map((e) {
                  if (e is Map) {
                    return readString(
                      Map<String, dynamic>.from(e),
                      'surface_id',
                      'surfaceId',
                    );
                  }
                  return e.toString();
                })
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
      children: children is List
          ? children
                .whereType<Map>()
                .map(
                  (e) =>
                      CatalogNavigation.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }

  JsonMap toJson() => {
    'navigation_id': navigationId,
    'module_id': moduleId,
    'parent_navigation_id': parentNavigationId,
    'navigation_code': navigationCode,
    'name': name,
    'label': label,
    'localization_key': localizationKey,
    'path': path,
    'page_type': pageType,
    'icon': icon,
    'section_code': sectionCode,
    'sort_order': sortOrder,
    'is_enabled': isEnabled,
    'requires_auth': requiresAuth,
    'surface_ids': surfaceIds,
  };
}
