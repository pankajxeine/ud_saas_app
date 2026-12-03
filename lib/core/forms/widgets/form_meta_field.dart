import 'package:flutter/material.dart';

import '../models/field_meta.dart';

class FormMetaField extends StatelessWidget {
  const FormMetaField({
    super.key,
    required this.field,
    required this.value,
    this.title,
  });

  final FieldMeta<dynamic> field;
  final Object? value;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title ?? field.label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(_displayValue(), style: theme.textTheme.bodyLarge),
      ],
    );
  }

  String _displayValue() {
    final currentValue = value;
    if (field.type == EntityFieldType.password && currentValue != null) {
      return '********';
    }

    if (currentValue == null) return '-';

    if (currentValue is bool) return currentValue ? 'Yes' : 'No';

    if (currentValue is Iterable) {
      final values = currentValue
          .map(_displayScalar)
          .where((item) => item.isNotEmpty)
          .toList();
      return values.isEmpty ? '-' : values.join(', ');
    }

    return _displayScalar(currentValue);
  }

  String _displayScalar(Object? rawValue) {
    if (rawValue == null) return '';

    for (final option in field.options) {
      if (option.value == rawValue) return option.label;
    }

    final text = rawValue.toString();
    return text.trim().isEmpty ? '-' : text;
  }
}
