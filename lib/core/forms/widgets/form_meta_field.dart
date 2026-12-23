import 'package:material_ui/material_ui.dart';

import '../models/field_meta.dart';

class FormMetaField extends StatelessWidget {
  const FormMetaField({
    super.key,
    required this.field,
    required this.value,
    this.responseData,
    this.title,
  });

  final FieldMeta<dynamic> field;
  final Object? value;
  final Map<String, dynamic>? responseData;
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

    final referenceDisplay = _referenceDisplayValue();
    if (referenceDisplay != null) return referenceDisplay;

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

  String? _referenceDisplayValue() {
    final reference = field.reference;
    final responseField = reference?.responseField;
    print('Reference display value for field ${field.name}: $responseField');
    if (reference == null || responseField == null || responseField.isEmpty) {
      return null;
    }

    Object? responseValue = responseData;
    print("responseData for field ${field.name}: $responseData");
    for (final segment in responseField.split('.')) {
      if (responseValue is! Map) return null;
      responseValue = responseValue[segment];
    }

    final lookup = reference.lookup;
    if (responseValue is Map) {
      final displayValue = responseValue[lookup.displayField];
      print("displayValue for field ${field.name}: $displayValue");
      return displayValue == null ? null : _displayScalar(displayValue);
    }

    if (responseValue is Iterable) {
      final selectedValue = value;
      if (selectedValue == null) return null;

      for (final item in responseValue) {
        if (item is Map &&
            item[lookup.valueField] != null &&
            item[lookup.valueField].toString() == selectedValue.toString()) {
          final displayValue = item[lookup.displayField];
          return displayValue == null ? null : _displayScalar(displayValue);
        }
      }
    }

    return null;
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
