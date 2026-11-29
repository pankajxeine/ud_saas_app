class MetadataApiPaths {
  MetadataApiPaths._();

  static const modules = '/meta-module';
  static const moduleVersions = '/module_version';

  static String moduleById(String moduleId) =>
      '$modules/${Uri.encodeComponent(moduleId)}';

  static String versionById(String versionId) =>
      '$moduleVersions/${Uri.encodeComponent(versionId)}';
}
