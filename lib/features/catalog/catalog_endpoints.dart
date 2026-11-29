class CatalogEndpoints {
  CatalogEndpoints._();

  static const String application = '/application';

  static const String module = '/module';
  static const String categoryEndpoint = '/module_category';
  static const String navigationEndpoint = '/module_navigation';
  static const String surfaceEndpoint = '/navigation_surface';
  static String applicationById(String applicationId) =>
      '$application/${Uri.encodeComponent(applicationId)}';

  static String moduleById(String moduleId) =>
      '$module/${Uri.encodeComponent(moduleId)}';

  static const String moduleCategory = '/module_category';

  static String moduleCategoryById(String categoryId) =>
      '/module_category/${Uri.encodeComponent(categoryId)}';

  static const String moduleNavigation = '/module_navigation';

  static String moduleNavigationById(String navigationId) =>
      '/module_navigation/${Uri.encodeComponent(navigationId)}';

  static const String navigationSurface = '/navigation_surface';
}
