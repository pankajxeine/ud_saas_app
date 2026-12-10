import 'entity_schema_utils.dart';

class EntityPermissionService {
  EntityPermissionService({
    required Set<String> permissions,
    this.allowUnrestricted = false,
  }) : _permissions = permissions;

  final Set<String> _permissions;
  final bool allowUnrestricted;

  Set<String> get permissions => Set.unmodifiable(_permissions);

  // ------------------------------------------------------------
  // Generic permission checks
  // ------------------------------------------------------------

  bool hasPermission(String? permission) {
    if (allowUnrestricted) return true;
    if (permission == null || permission.isEmpty) return false;

    return _permissions.contains(permission) || _permissions.contains('*');
  }

  bool hasAll(List<String> required) => required.every(hasPermission);

  bool hasAny(List<String> required) => required.any(hasPermission);

  // ------------------------------------------------------------
  // Operation permissions
  // ------------------------------------------------------------

  bool canPerform(JsonMap schema, EntityOperation operation) {
    final api = EntitySchemaUtils.apiFor(schema, operation);

    if (api == null || api['enabled'] != true) {
      return false;
    }

    return hasPermission(api['permission'] as String?);
  }

  bool canList(JsonMap schema) => canPerform(schema, EntityOperation.list);

  bool canView(JsonMap schema) => canPerform(schema, EntityOperation.detail);

  bool canCreate(JsonMap schema) => canPerform(schema, EntityOperation.create);

  bool canUpdate(JsonMap schema) => canPerform(schema, EntityOperation.update);

  bool canDelete(JsonMap schema) => canPerform(schema, EntityOperation.delete);

  // ------------------------------------------------------------
  // Field permissions
  // ------------------------------------------------------------

  String? fieldPermission(JsonMap field, EntityViewMode mode) {
    final security = field['security'];
    if (security is! Map) return null;

    final permissions = security['permissions'];
    if (permissions is! Map) return null;

    final key = switch (mode) {
      EntityViewMode.table || EntityViewMode.detail => 'read',
      EntityViewMode.create => 'create',
      EntityViewMode.edit => 'update',
    };

    final permission = permissions[key];
    return permission is String ? permission : null;
  }

  bool canReadField(JsonMap field) =>
      hasPermission(fieldPermission(field, EntityViewMode.detail));

  bool canCreateField(JsonMap field) =>
      hasPermission(fieldPermission(field, EntityViewMode.create));

  bool canUpdateField(JsonMap field) =>
      hasPermission(fieldPermission(field, EntityViewMode.edit));

  bool canAccessField(JsonMap field, EntityViewMode mode) {
    switch (mode) {
      case EntityViewMode.table:
      case EntityViewMode.detail:
        return canReadField(field);

      case EntityViewMode.create:
        return canCreateField(field);

      case EntityViewMode.edit:
        return canUpdateField(field);
    }
  }

  List<JsonMap> accessibleFields(JsonMap schema, EntityViewMode mode) {
    return EntitySchemaUtils.fieldsForMode(
      schema,
      mode,
    ).where((field) => canAccessField(field, mode)).toList();
  }

  // ------------------------------------------------------------
  // Record-level helpers
  // ------------------------------------------------------------

  bool canShowAction(JsonMap schema, String operation) {
    final parsed = EntityOperation.values.where(
      (item) => item.name == operation,
    );

    if (parsed.isEmpty) return false;
    return canPerform(schema, parsed.first);
  }
}
