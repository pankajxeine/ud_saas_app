import 'entity_schema_utils.dart';
import 'entity_permission_service.dart';

class EntityFormUtils {
  EntityFormUtils._();

  static JsonMap initialValues(
    JsonMap schema, {
    EntityViewMode mode = EntityViewMode.create,
    JsonMap data = const {},
    EntityPermissionService? permissions,
  }) {
    final values = EntitySchemaUtils.initialValues(
      schema,
      mode: mode,
      existingData: data,
    );

    if (permissions == null) return values;

    final allowed = permissions
        .accessibleFields(schema, mode)
        .map(EntitySchemaUtils.fieldName)
        .toSet();

    return Map<String, dynamic>.fromEntries(
      values.entries.where((entry) => allowed.contains(entry.key)),
    );
  }

  static List<JsonMap> fields(
    JsonMap schema,
    EntityViewMode mode, {
    EntityPermissionService? permissions,
  }) {
    final fields = EntitySchemaUtils.fieldsForMode(schema, mode);

    return permissions == null
        ? fields
        : fields
              .where((field) => permissions.canAccessField(field, mode))
              .toList();
  }

  static List<JsonMap> requiredFields(
    JsonMap schema,
    EntityViewMode mode, {
    EntityPermissionService? permissions,
  }) {
    return fields(
      schema,
      mode,
      permissions: permissions,
    ).where((field) => EntitySchemaUtils.isRequired(field, mode)).toList();
  }

  static List<JsonMap> readOnlyFields(
    JsonMap schema,
    EntityViewMode mode, {
    EntityPermissionService? permissions,
  }) {
    return fields(
      schema,
      mode,
      permissions: permissions,
    ).where((field) => EntitySchemaUtils.isReadOnly(field, mode)).toList();
  }

  static Map<String, List<JsonMap>> sections(
    JsonMap schema,
    EntityViewMode mode, {
    EntityPermissionService? permissions,
  }) {
    final result = <String, List<JsonMap>>{};

    for (final section in EntitySchemaUtils.sections(schema)) {
      final id = section['id']?.toString() ?? 'basic';

      result[id] = fields(
        schema,
        mode,
        permissions: permissions,
      ).where((field) => EntitySchemaUtils.fieldSection(field) == id).toList();
    }

    // Include fields without a matching section definition.
    for (final field in fields(schema, mode, permissions: permissions)) {
      final id = EntitySchemaUtils.fieldSection(field);
      result.putIfAbsent(id, () => []);
      if (!result[id]!.contains(field)) {
        result[id]!.add(field);
      }
    }

    return result;
  }

  static List<JsonMap> validators(JsonMap field) =>
      EntitySchemaUtils.validationRules(field);

  static List<JsonMap> businessRules(JsonMap field) =>
      EntitySchemaUtils.businessRules(field);

  static bool isFieldReadOnly(JsonMap field, EntityViewMode mode) =>
      EntitySchemaUtils.isReadOnly(field, mode);
}
