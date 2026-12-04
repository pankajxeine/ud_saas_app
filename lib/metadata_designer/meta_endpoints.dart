class MetadataApiPaths {
  MetadataApiPaths._();

  // ui paths
  static const uiModules = '/metadata-modules';
  static const uiModuleVersions = '/metadata-modules-version';
  //api paths
  static const modules = '/meta-module';
  static const moduleVersions = '/module_version';

  static String moduleById(String moduleId) =>
      '$modules/${Uri.encodeComponent(moduleId)}';

  static String versionById(String versionId) =>
      '$moduleVersions/${Uri.encodeComponent(versionId)}';

  static String appModuleById(String moduleId) =>
      '$uiModules/${Uri.encodeComponent(moduleId)}';

  static String appVersionById(String versionId) =>
      '$uiModuleVersions/${Uri.encodeComponent(versionId)}';
}
