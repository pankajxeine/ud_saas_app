import 'entity_schema_utils.dart';

class EntityFieldUtils {
  EntityFieldUtils._();

  // ------------------------------------------------------------
  // Field metadata
  // ------------------------------------------------------------

  static String name(JsonMap field) => EntitySchemaUtils.fieldName(field);

  static String label(JsonMap field) => EntitySchemaUtils.fieldLabel(field);

  static String widget(JsonMap field) => EntitySchemaUtils.fieldWidget(field);

  static String type(JsonMap field) => EntitySchemaUtils.fieldType(field);

  static String placeholder(JsonMap field) {
    final ui = field['ui'];
    if (ui is Map && ui['placeholder'] is String) {
      return ui['placeholder'] as String;
    }
    return 'Enter ${label(field)}';
  }

  static String? hint(JsonMap field) {
    final ui = field['ui'];
    return ui is Map ? ui['hint'] as String? : null;
  }

  static String? helperText(JsonMap field) {
    final ui = field['ui'];
    return ui is Map ? ui['helperText'] as String? : null;
  }

  static String? tooltip(JsonMap field) {
    final ui = field['ui'];
    return ui is Map ? ui['tooltip'] as String? : null;
  }

  static bool isHidden(JsonMap field) =>
      field['ui'] is Map && (field['ui'] as Map)['hidden'] == true;

  static bool isBoolean(JsonMap field) => type(field) == 'boolean';

  static bool isNumeric(JsonMap field) =>
      const {'integer', 'number', 'decimal'}.contains(type(field));

  static bool isDate(JsonMap field) =>
      const {'date', 'datetime', 'time'}.contains(type(field));

  static bool isText(JsonMap field) =>
      const {'string', 'text', 'uuid'}.contains(type(field));

  static bool isReference(JsonMap field) =>
      EntitySchemaUtils.isReference(field);

  // ------------------------------------------------------------
  // Masking
  // ------------------------------------------------------------

  static bool isMasked(JsonMap field) {
    final security = field['security'];
    if (security is! Map) return false;

    final masking = security['masking'];
    return masking is Map && masking['enabled'] == true;
  }

  static dynamic maskValue(JsonMap field, dynamic value) {
    if (!isMasked(field) || value == null) return value;

    final security = field['security'] as Map;
    final masking = security['masking'] as Map;
    final strategy = masking['strategy']?.toString();

    final text = value.toString();

    switch (strategy) {
      case 'full':
        return '*' * text.length;

      case 'partial':
        if (text.length <= 4) return '*' * text.length;
        return '${'*' * (text.length - 4)}${text.substring(text.length - 4)}';

      case 'email':
        final parts = text.split('@');
        if (parts.length != 2 || parts.first.isEmpty) {
          return '***';
        }
        return '${parts.first[0]}***@${parts.last}';

      case 'none':
      default:
        return value;
    }
  }

  // ------------------------------------------------------------
  // Formatting
  // ------------------------------------------------------------

  static String formatValue(
    JsonMap field,
    dynamic value, {
    bool applyMasking = true,
  }) {
    if (value == null) return '-';

    if (applyMasking && isMasked(field)) {
      return maskValue(field, value).toString();
    }

    switch (type(field)) {
      case 'boolean':
        return value == true ? 'Yes' : 'No';

      case 'datetime':
      case 'date':
        return _formatDate(value);

      default:
        return value.toString();
    }
  }

  static String _formatDate(dynamic value) {
    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final local = date.toLocal();

    String two(int number) => number.toString().padLeft(2, '0');

    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }
}
