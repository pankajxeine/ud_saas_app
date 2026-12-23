import 'entity_schema_utils.dart';
import 'entity_permission_service.dart';

class EntityGridUtils {
  EntityGridUtils._();

  static List<JsonMap> columns(JsonMap schema) {
    return EntitySchemaUtils.tableFields(schema);
  }

  static List<String> columnNames(JsonMap schema) {
    return columns(schema)
        .map(EntitySchemaUtils.fieldName)
        .where((name) => name.isNotEmpty)
        .toList();
  }

  static List<String> searchFields(JsonMap schema) =>
      EntitySchemaUtils.quickSearchFields(schema);

  static JsonMap defaultSort(JsonMap schema) =>
      EntitySchemaUtils.defaultSort(schema);

  static int pageSize(JsonMap schema) => EntitySchemaUtils.pageSize(schema);

  static List<JsonMap> filters(JsonMap schema) =>
      EntitySchemaUtils.filters(schema);

  static dynamic cellValue(JsonMap row, JsonMap field) {
    return row[EntitySchemaUtils.fieldName(field)];
  }

  static bool canShowCreate(
    JsonMap schema,
    EntityPermissionService permissionService,
  ) => permissionService.canCreate(schema);

  static bool canShowEdit(
    JsonMap schema,
    EntityPermissionService permissionService,
  ) => permissionService.canUpdate(schema);

  static bool canShowDelete(
    JsonMap schema,
    EntityPermissionService permissionService,
  ) => permissionService.canDelete(schema);

  static bool canShowDetail(
    JsonMap schema,
    EntityPermissionService permissionService,
  ) => permissionService.canView(schema);
}
