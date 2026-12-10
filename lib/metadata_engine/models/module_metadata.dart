import 'package:equatable/equatable.dart';

import '../../metadata_designer/models/metadata_module.dart';
import '../../metadata_designer/models/metadata_schema.dart';

/// Immutable runtime snapshot of a published module definition.
class ModuleMetadata extends Equatable {
  const ModuleMetadata({
    required this.tenantId,
    required this.moduleId,
    required this.version,
    required this.module,
    required this.schema,
  });

  factory ModuleMetadata.fromModule({
    required String tenantId,
    required MetaModule module,
  }) {
    final version = module.activeVersion;
    if (version == null) {
      throw StateError('Module "${module.moduleId}" has no current schema.');
    }

    return ModuleMetadata(
      tenantId: tenantId,
      moduleId: module.moduleId,
      version: version.versionNo,
      module: module,
      schema: version.schemaJson,
    );
  }

  final String tenantId;
  final String moduleId;
  final int version;
  final MetaModule module;
  final MetadataSchema schema;

  String get title => schema.title ?? module.moduleName;

  String get primaryKey => schema.primaryKey ?? 'id';

  String? idForRecord(Map<String, dynamic> record) {
    final detailPath = schema.api?.getOperation('detail')?.path;
    if (detailPath != null) {
      final placeholders = RegExp(
        r'\{([^{}]+)\}|(?<=/):([A-Za-z_][A-Za-z0-9_]*)',
      ).allMatches(detailPath);
      for (final placeholder in placeholders) {
        final name = placeholder.group(1) ?? placeholder.group(2);
        final value = name == null ? null : record[name];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
    }

    final value = record[primaryKey];
    return value == null || value.toString().isEmpty ? null : value.toString();
  }

  @override
  List<Object?> get props => [tenantId, moduleId, version, module, schema];
}
