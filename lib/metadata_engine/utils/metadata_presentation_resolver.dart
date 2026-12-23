import 'package:material_ui/material_ui.dart';

import '../../core/widgets/list/entity_model.dart';
import '../../metadata_designer/models/metadata_presentation.dart';
import '../models/module_metadata.dart';

/// Resolves the schema presentation contract into the callbacks expected by
/// [EntityListPage]. It intentionally knows nothing about a concrete module.
class MetadataPresentationResolver {
  MetadataPresentationResolver(this.metadata);

  final ModuleMetadata metadata;

  MetadataPresentation? get config => metadata.schema.presentation;

  String title(Map<String, dynamic> record) =>
      _value(config?.title, record) ?? metadata.title;

  String? subtitle(Map<String, dynamic> record) =>
      _joined(config?.subtitle, record);

  String? description(Map<String, dynamic> record) =>
      _joined(config?.description, record);

  IconData icon() => _icon(config?.icon) ?? Icons.widgets_outlined;

  EntityStatus? status(Map<String, dynamic> record) {
    final definition = config?.status;
    if (definition == null || definition.field.isEmpty) return null;
    final raw = record[definition.field];
    if (raw == null) return null;
    final value = definition.mapping[raw.toString()] ?? raw.toString();
    return switch (value.toLowerCase()) {
      'active' => EntityStatus.active,
      'inactive' => EntityStatus.inactive,
      'draft' => EntityStatus.draft,
      'pending' => EntityStatus.pending,
      'archived' => EntityStatus.archived,
      _ => null,
    };
  }

  List<EntityMetadata> cardMetadata(Map<String, dynamic> record) {
    final definitions = config?.metadata ?? const [];
    return [
      for (final definition in definitions)
        if (_hasValue(record[definition.field]))
          EntityMetadata(
            label: '${definition.label}: ${record[definition.field]}',
            icon: _icon(definition.icon),
            color: _color(definition.color),
          ),
    ];
  }

  List<EntityStat> statistics({required int total, required List<Map<String, dynamic>> records}) {
    final definitions = config?.statistics ?? const [];
    return [
      for (final definition in definitions)
        EntityStat(
          label: definition.label,
          value: _statValue(definition.source, total: total, records: records),
          icon: _icon(definition.icon) ?? Icons.analytics_outlined,
          color: _color(definition.color),
        ),
    ];
  }

  String? _value(MetadataPresentationValue? definition, Map<String, dynamic> record) {
    if (definition == null) return null;
    for (final field in definition.fields) {
      final value = record[field];
      if (_hasValue(value)) return value.toString();
    }
    return definition.fallback;
  }

  String? _joined(MetadataPresentationValue? definition, Map<String, dynamic> record) {
    if (definition == null) return null;
    final values = definition.fields
        .map((field) => record[field])
        .where(_hasValue)
        .map((value) => value.toString())
        .toList();
    return values.isEmpty ? definition.fallback : values.join(definition.separator);
  }

  String _statValue(String source, {required int total, required List<Map<String, dynamic>> records}) {
    switch (source) {
      case 'pagination.total':
      case 'total':
        return total.toString();
      case 'records.length':
      case 'count':
        return records.length.toString();
      default:
        return source;
    }
  }

  static bool _hasValue(dynamic value) =>
      value != null && value.toString().trim().isNotEmpty;

  static IconData? _icon(String? name) => switch (name?.toLowerCase()) {
        'business' => Icons.business_outlined,
        'category' => Icons.category_outlined,
        'public' => Icons.public_outlined,
        'groups' => Icons.groups_outlined,
        'person' => Icons.person_outline,
        'email' => Icons.email_outlined,
        'phone' => Icons.phone_outlined,
        'calendar' => Icons.calendar_today_outlined,
        'analytics' => Icons.analytics_outlined,
        'check' => Icons.check_circle_outline,
        'warning' => Icons.warning_amber_outlined,
        _ => null,
      };

  static Color? _color(String? name) => switch (name?.toLowerCase()) {
        'primary' => Colors.blue,
        'success' || 'green' => Colors.green,
        'warning' || 'orange' => Colors.orange,
        'error' || 'red' => Colors.red,
        'purple' => Colors.purple,
        'grey' || 'gray' => Colors.grey,
        _ => null,
      };
}
