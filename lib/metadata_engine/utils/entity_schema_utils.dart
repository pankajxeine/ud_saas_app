import 'package:flutter/foundation.dart';

typedef JsonMap = Map<String, dynamic>;

enum EntityOperation { list, detail, create, update, delete }

enum EntityViewMode { table, detail, create, edit }

class EntitySchemaUtils {
  EntitySchemaUtils._();

  // ------------------------------------------------------------
  // Basic schema properties
  // ------------------------------------------------------------

  static String get entity => '';

  static String entityName(JsonMap schema) => _string(schema['entity']);

  static String title(JsonMap schema) =>
      _string(schema['title'], fallback: entityName(schema));

  static String table(JsonMap schema) => _string(schema['table']);

  static String primaryKey(JsonMap schema) => _string(schema['primaryKey']);

  static int pageSize(JsonMap schema, {int fallback = 20}) {
    final value = schema['grid']?['pageSize'];
    return value is num ? value.toInt() : fallback;
  }

  static JsonMap defaultSort(JsonMap schema) =>
      _map(schema['grid']?['defaultSort']);

  static String defaultSortField(JsonMap schema) =>
      _string(defaultSort(schema)['field']);

  static String defaultSortDirection(JsonMap schema) =>
      _string(defaultSort(schema)['direction'], fallback: 'asc');

  // ------------------------------------------------------------
  // API metadata
  // ------------------------------------------------------------

  static List<JsonMap> apiDefinitions(JsonMap schema) => _maps(schema['api']);

  static List<JsonMap> enabledApis(JsonMap schema) =>
      apiDefinitions(schema).where((api) => api['enabled'] == true).toList();

  static JsonMap? apiFor(JsonMap schema, EntityOperation operation) {
    final name = operation.name;

    for (final api in enabledApis(schema)) {
      if (_string(api['operation']) == name) {
        return api;
      }
    }

    return null;
  }

  static bool hasOperation(JsonMap schema, EntityOperation operation) =>
      apiFor(schema, operation) != null;

  static String? permissionFor(JsonMap schema, EntityOperation operation) {
    final permission = apiFor(schema, operation)?['permission'];
    return permission is String && permission.isNotEmpty ? permission : null;
  }

  static String? endpoint(
    JsonMap schema,
    EntityOperation operation, {
    Map<String, dynamic> pathParams = const {},
  }) {
    final api = apiFor(schema, operation);
    if (api == null) return null;

    var path = _string(api['path']);

    pathParams.forEach((key, value) {
      path = path.replaceAll('{$key}', Uri.encodeComponent('$value'));
    });

    // Do not send unresolved path parameters.
    if (RegExp(r'\{[^}]+\}').hasMatch(path)) {
      return null;
    }

    return path;
  }

  static String? httpMethod(JsonMap schema, EntityOperation operation) {
    final method = apiFor(schema, operation)?['method'];
    return method is String ? method.toUpperCase() : null;
  }

  // ------------------------------------------------------------
  // Fields
  // ------------------------------------------------------------

  static List<JsonMap> fields(JsonMap schema) => _maps(schema['fields']);

  static JsonMap? field(JsonMap schema, String name) {
    for (final item in fields(schema)) {
      if (item['name'] == name) return item;
    }
    return null;
  }

  static List<JsonMap> fieldsForMode(
    JsonMap schema,
    EntityViewMode mode, {
    bool includeHidden = false,
  }) {
    final modeName = mode.name;

    return fields(schema).where((field) {
      final ui = _map(field['ui']);
      final visibility = _map(field['visibility']);
      final show = _strings(visibility['show']);

      if (!includeHidden && ui['hidden'] == true) {
        return false;
      }

      return show.contains(modeName);
    }).toList();
  }

  static List<JsonMap> tableFields(JsonMap schema) =>
      fieldsForMode(schema, EntityViewMode.table);

  static List<JsonMap> detailFields(JsonMap schema) =>
      fieldsForMode(schema, EntityViewMode.detail);

  static List<JsonMap> createFields(JsonMap schema) =>
      fieldsForMode(schema, EntityViewMode.create);

  static List<JsonMap> editFields(JsonMap schema) =>
      fieldsForMode(schema, EntityViewMode.edit);

  static List<JsonMap> requiredFields(JsonMap schema, EntityViewMode mode) {
    return fieldsForMode(schema, mode).where((field) {
      return _strings(
        _map(field['visibility'])['required'],
      ).contains(mode.name);
    }).toList();
  }

  static List<JsonMap> readOnlyFields(JsonMap schema, EntityViewMode mode) {
    return fieldsForMode(schema, mode).where((field) {
      return _strings(
        _map(field['visibility'])['readOnly'],
      ).contains(mode.name);
    }).toList();
  }

  static bool isRequired(JsonMap field, EntityViewMode mode) =>
      _strings(_map(field['visibility'])['required']).contains(mode.name);

  static bool isReadOnly(JsonMap field, EntityViewMode mode) =>
      _strings(_map(field['visibility'])['readOnly']).contains(mode.name);

  static bool isNullable(JsonMap field) => field['nullable'] == true;

  static String fieldName(JsonMap field) => _string(field['name']);

  static String fieldLabel(JsonMap field) =>
      _string(field['label'], fallback: fieldName(field));

  static String fieldType(JsonMap field) =>
      _string(field['type'], fallback: 'string');

  static String fieldWidget(JsonMap field) =>
      _string(field['widget'], fallback: 'text');

  static String fieldFormat(JsonMap field) => _string(field['format']);

  static String fieldSection(JsonMap field) =>
      _string(field['section'], fallback: 'basic');

  static dynamic fieldDefault(JsonMap field) =>
      field.containsKey('default') ? field['default'] : null;

  // ------------------------------------------------------------
  // Sections
  // ------------------------------------------------------------

  static List<JsonMap> sections(JsonMap schema) => _maps(schema['sections']);

  static JsonMap? section(JsonMap schema, String id) {
    for (final item in sections(schema)) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  static List<JsonMap> fieldsInSection(
    JsonMap schema,
    String sectionId,
    EntityViewMode mode,
  ) {
    return fieldsForMode(
      schema,
      mode,
    ).where((field) => fieldSection(field) == sectionId).toList();
  }

  static Map<String, List<JsonMap>> groupedFields(
    JsonMap schema,
    EntityViewMode mode,
  ) {
    final result = <String, List<JsonMap>>{};

    for (final section in sections(schema)) {
      final id = _string(section['id']);
      result[id] = fieldsInSection(schema, id, mode);
    }

    // Fields without a declared section go into basic.
    for (final field in fieldsForMode(schema, mode)) {
      final id = fieldSection(field);
      result.putIfAbsent(id, () => []);
      if (!result[id]!.contains(field)) {
        result[id]!.add(field);
      }
    }

    return result;
  }

  // ------------------------------------------------------------
  // Search and filters
  // ------------------------------------------------------------

  static List<String> quickSearchFields(JsonMap schema) =>
      _strings(_map(schema['search'])['quickSearch']);

  static List<JsonMap> filters(JsonMap schema) =>
      _maps(_map(schema['search'])['filters']);

  // ------------------------------------------------------------
  // Reference fields
  // ------------------------------------------------------------

  static bool isReference(JsonMap field) =>
      fieldWidget(field) == 'reference' || field.containsKey('reference');

  static JsonMap referenceConfig(JsonMap field) => _map(field['reference']);

  static JsonMap referenceLookup(JsonMap field) =>
      _map(referenceConfig(field)['lookup']);

  static String? referenceEndpoint(JsonMap field) {
    final endpoint = referenceLookup(field)['endpoint'];
    return endpoint is String ? endpoint : null;
  }

  static String referenceValueField(JsonMap field) =>
      _string(referenceLookup(field)['valueField']);

  static String referenceDisplayField(JsonMap field) =>
      _string(referenceLookup(field)['displayField']);

  // ------------------------------------------------------------
  // Defaults and data
  // ------------------------------------------------------------

  static JsonMap initialValues(
    JsonMap schema, {
    EntityViewMode mode = EntityViewMode.create,
    JsonMap existingData = const {},
  }) {
    final result = <String, dynamic>{};

    for (final field in fieldsForMode(schema, mode)) {
      final name = fieldName(field);

      if (name.isEmpty) continue;

      if (existingData.containsKey(name)) {
        result[name] = existingData[name];
      } else if (field.containsKey('default')) {
        result[name] = field['default'];
      } else {
        result[name] = _defaultForType(fieldType(field));
      }
    }

    return result;
  }

  static JsonMap buildPayload(
    JsonMap schema,
    JsonMap values, {
    required EntityViewMode mode,
  }) {
    final result = <String, dynamic>{};

    for (final field in fields(schema)) {
      final name = fieldName(field);
      if (name.isEmpty || !values.containsKey(name)) continue;

      if (isReadOnly(field, mode)) continue;

      result[name] = values[name];
    }

    return result;
  }

  static JsonMap sanitizeData(JsonMap schema, JsonMap data) {
    final allowed = fields(schema).map(fieldName).toSet();

    return Map<String, dynamic>.fromEntries(
      data.entries.where((entry) => allowed.contains(entry.key)),
    );
  }

  // ------------------------------------------------------------
  // Validation metadata
  // ------------------------------------------------------------

  static List<JsonMap> validationRules(JsonMap field) =>
      _maps(field['validationRules']);

  static List<JsonMap> businessRules(JsonMap field) => _maps(field['rules']);

  static bool hasValidation(JsonMap field) => validationRules(field).isNotEmpty;

  // ------------------------------------------------------------
  // Internal helpers
  // ------------------------------------------------------------

  static dynamic _defaultForType(String type) {
    switch (type) {
      case 'boolean':
        return false;
      case 'integer':
      case 'number':
      case 'decimal':
        return 0;
      default:
        return null;
    }
  }

  static JsonMap _map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  static List<JsonMap> _maps(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static List<String> _strings(dynamic value) {
    if (value is! List) return [];
    return value.whereType<String>().toList();
  }

  static String _string(dynamic value, {String fallback = ''}) =>
      value is String && value.isNotEmpty ? value : fallback;
}
