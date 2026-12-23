import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';

import '../bloc/metadata_bloc.dart';
import '../bloc/metadata_event.dart';

/// Edits the field mappings consumed by generated card/list pages.
class PresentationEditor extends StatelessWidget {
  const PresentationEditor({super.key});

  static final _meta = entityMetaFromJson(const {
    'entityName': 'Presentation',
    'fields': [
      {
        'name': 'titleFields',
        'label': 'Title fields',
        'description': 'Comma-separated fallback order, e.g. display_name, legal_name',
      },
      {
        'name': 'subtitleFields',
        'label': 'Subtitle fields',
        'description': 'Comma-separated fields shown below the title',
      },
      {
        'name': 'descriptionFields',
        'label': 'Description fields',
        'description': 'Comma-separated fields shown in the card body',
      },
      {
        'name': 'icon',
        'label': 'Icon name',
        'description': 'Example: business, category, public, groups',
      },
      {
        'name': 'statusField',
        'label': 'Status field',
        'description': 'Field used to render the record status badge',
      },
      {
        'name': 'metadataFields',
        'label': 'Card metadata fields',
        'description': 'Comma-separated fields shown in card metadata',
      },
      {
        'name': 'statistics',
        'label': 'Statistics',
        'description': 'Comma-separated label=source pairs, e.g. Total=pagination.total',
      },
    ],
  });

  @override
  Widget build(BuildContext context) {
    final schema = context.select(
      (MetadataBloc bloc) => bloc.state.metadata?.schemaJson,
    );
    if (schema == null) {
      return const PageStateView(
        type: PageStateType.empty,
        title: 'No schema loaded',
        message: 'Load a schema before editing its presentation.',
      );
    }

    final presentation = schema.presentation;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AppReactiveForm(
        key: ValueKey('presentation-${schema.entity}-${schema.title}'),
        meta: _meta,
        initialData: {
          'titleFields': presentation?.title?.fields.join(', ') ?? '',
          'subtitleFields': presentation?.subtitle?.fields.join(', ') ?? '',
          'descriptionFields': presentation?.description?.fields.join(', ') ?? '',
          'icon': presentation?.icon ?? '',
          'statusField': presentation?.status?.field ?? '',
          'metadataFields': presentation?.metadata.map((item) => item.field).join(', ') ?? '',
          'statistics': presentation?.statistics
                  .map((item) => '${item.label}=${item.source}')
                  .join(', ') ??
              '',
        },
        onSubmit: (data) async {
          final updated = Map<String, dynamic>.from(
            presentation?.toJson() ?? const <String, dynamic>{},
          );
          _setValue(updated, 'title', _fields(data['titleFields']), () => {
            'fields': _fields(data['titleFields']),
            'fallback': schema.title ?? 'Record',
          });
          _setValue(updated, 'subtitle', _fields(data['subtitleFields']), () => {
            'fields': _fields(data['subtitleFields']),
          });
          _setValue(updated, 'description', _fields(data['descriptionFields']), () => {
            'fields': _fields(data['descriptionFields']),
          });

          final icon = data['icon']?.toString().trim() ?? '';
          if (icon.isEmpty) {
            updated.remove('icon');
          } else {
            updated['icon'] = icon;
          }

          final statusField = data['statusField']?.toString().trim() ?? '';
          if (statusField.isEmpty) {
            updated.remove('status');
          } else {
            final currentStatus = presentation?.status;
            updated['status'] = {
              'field': statusField,
              if (currentStatus?.mapping.isNotEmpty == true)
                'mapping': currentStatus!.mapping,
            };
          }

          final metadataFields = _fields(data['metadataFields']);
          if (metadataFields.isEmpty) {
            updated.remove('metadata');
          } else {
            final existing = {
              for (final item in presentation?.metadata ?? const []) item.field: item,
            };
            updated['metadata'] = metadataFields.map((field) {
              final item = existing[field];
              return {
                'field': field,
                'label': item?.label ?? _label(field),
                if (item?.icon != null) 'icon': item!.icon,
                if (item?.color != null) 'color': item!.color,
              };
            }).toList();
          }

          final statistics = _statistics(data['statistics']);
          if (statistics.isEmpty) {
            updated.remove('statistics');
          } else {
            final existing = {
              for (final item in presentation?.statistics ?? const [])
                '${item.label}=${item.source}': item,
            };
            updated['statistics'] = statistics.entries.map((entry) {
              final old = existing['${entry.key}=${entry.value}'];
              return {
                'label': entry.key,
                'source': entry.value,
                if (old?.icon != null) 'icon': old!.icon,
                if (old?.color != null) 'color': old!.color,
              };
            }).toList();
          }

          context.read<MetadataBloc>().add(
            UpdateRootProperty('presentation', updated),
          );
        },
      ),
    );
  }

  static List<String> _fields(dynamic value) => value
      ?.toString()
      .split(',')
      .map((field) => field.trim())
      .where((field) => field.isNotEmpty)
      .toList() ?? const [];

  static void _setValue(
    Map<String, dynamic> target,
    String key,
    List<String> fields,
    Map<String, dynamic> Function() value,
  ) {
    if (fields.isEmpty) {
      target.remove(key);
    } else {
      target[key] = value();
    }
  }

  static String _label(String field) => field
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');

  static Map<String, String> _statistics(dynamic value) {
    final result = <String, String>{};
    for (final raw in value?.toString().split(',') ?? const <String>[]) {
      final separator = raw.indexOf('=');
      if (separator <= 0) continue;
      final label = raw.substring(0, separator).trim();
      final source = raw.substring(separator + 1).trim();
      if (label.isNotEmpty && source.isNotEmpty) result[label] = source;
    }
    return result;
  }
}
