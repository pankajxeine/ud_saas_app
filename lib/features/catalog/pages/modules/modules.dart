import 'package:flutter/material.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/forms/models/field_meta.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';

import 'generic_metadata_entity_page.dart';

class ModuleRecord {
  final String id;
  final String name;
  final String code;
  final String description;
  final String application;
  final String version;
  final String status;
  final IconData icon;
  final Color? color;

  const ModuleRecord({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.application,
    required this.version,
    required this.status,
    this.icon = Icons.widgets_outlined,
    this.color,
  });
}

class MetadataModulesPage extends StatelessWidget {
  const MetadataModulesPage({
    super.key,
    required this.modules,
    required this.onSave,
    this.onEdit,
    this.onModuleSelected,
    this.loading = false,
    this.error,
    this.onRetry,
  });

  final List<ModuleRecord> modules;
  final Future<void> Function(
    ModuleRecord module,
    Map<String, dynamic> data,
  )
  onSave;
  final ValueChanged<ModuleRecord>? onEdit;
  final ValueChanged<ModuleRecord>? onModuleSelected;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  static const EntityMeta _formMeta = EntityMeta(
    entityName: 'Module',
    fields: [
      FieldMeta<String>(
        name: 'id',
        label: 'Module ID',
        type: EntityFieldType.text,
        editable: false,
      ),
      FieldMeta<String>(
        name: 'name',
        label: 'Module name',
        type: EntityFieldType.text,
        validationRules: {'required': true},
      ),
      FieldMeta<String>(
        name: 'code',
        label: 'Module code',
        type: EntityFieldType.text,
        validationRules: {'required': true},
      ),
      FieldMeta<String>(
        name: 'description',
        label: 'Description',
        type: EntityFieldType.textarea,
      ),
      FieldMeta<String>(
        name: 'application',
        label: 'Application',
        type: EntityFieldType.text,
      ),
      FieldMeta<String>(
        name: 'version',
        label: 'Version',
        type: EntityFieldType.text,
      ),
      FieldMeta<String>(
        name: 'status',
        label: 'Status',
        type: EntityFieldType.select,
        options: [
          FieldOption<String>(label: 'Active', value: 'Active'),
          FieldOption<String>(label: 'Inactive', value: 'Inactive'),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final activeCount = modules.where((module) => module.status == 'Active').length;
    final inactiveCount = modules.length - activeCount;

    return GenericMetadataEntityPage<ModuleRecord>(
      title: 'Modules',
      description: 'Explore and manage catalog modules',
      items: modules,
      formMeta: _formMeta,
      keyBuilder: (module) => module.id,
      titleBuilder: (module) => module.name,
      subtitleBuilder: (module) => module.code,
      descriptionBuilder: (module) => module.description,
      iconBuilder: (module) => module.icon,
      statusBuilder: (module) => module.status == 'Active'
          ? EntityStatus.active
          : EntityStatus.inactive,
      formDataBuilder: (module) => {
        'id': module.id,
        'name': module.name,
        'code': module.code,
        'description': module.description,
        'application': module.application,
        'version': module.version,
        'status': module.status,
      },
      onSave: onSave,
      onEdit: onEdit,
      onSelected: onModuleSelected,
      loading: loading,
      error: error,
      onRetry: onRetry,
      stats: [
        EntityStat(
          label: 'Total Modules',
          value: modules.length.toString(),
          icon: Icons.apps_rounded,
          color: Colors.blue,
        ),
        EntityStat(
          label: 'Active',
          value: activeCount.toString(),
          icon: Icons.check_circle_outline,
          color: Colors.green,
        ),
        EntityStat(
          label: 'Inactive',
          value: inactiveCount.toString(),
          icon: Icons.pause_circle_outline,
          color: Colors.orange,
        ),
      ],
    );
  }
}
