import 'entity_schema_utils.dart';

class EntityDataUtils {
  EntityDataUtils._();

  static dynamic getPrimaryKey(JsonMap schema, JsonMap record) {
    return record[EntitySchemaUtils.primaryKey(schema)];
  }

  static JsonMap extractRecord(dynamic response) {
    if (response is Map<String, dynamic>) {
      final body = response['body'];

      if (body is Map<String, dynamic>) {
        return body;
      }

      return response;
    }

    return {};
  }

  static List<JsonMap> extractRecords(dynamic response) {
    if (response is List) {
      return _toMaps(response);
    }

    if (response is Map) {
      final body = response['body'];

      if (body is List) {
        return _toMaps(body);
      }

      if (body is Map) {
        for (final key in ['data', 'items', 'records', 'rows']) {
          if (body[key] is List) {
            return _toMaps(body[key]);
          }
        }
      }

      for (final key in ['data', 'items', 'records', 'rows']) {
        if (response[key] is List) {
          return _toMaps(response[key]);
        }
      }
    }

    return [];
  }

  static int extractTotal(dynamic response) {
    if (response is! Map) return 0;

    final body = response['body'];
    final source = body is Map ? body : response;

    for (final key in ['total', 'count', 'totalCount']) {
      final value = source[key];
      if (value is num) return value.toInt();
    }

    return extractRecords(response).length;
  }

  static JsonMap removeNullValues(JsonMap data) {
    return Map<String, dynamic>.fromEntries(
      data.entries.where((entry) => entry.value != null),
    );
  }

  static JsonMap pick(JsonMap data, List<String> fields) {
    return {
      for (final field in fields)
        if (data.containsKey(field)) field: data[field],
    };
  }

  static JsonMap exclude(JsonMap data, List<String> fields) {
    final excluded = fields.toSet();

    return Map<String, dynamic>.fromEntries(
      data.entries.where((entry) => !excluded.contains(entry.key)),
    );
  }

  static List<JsonMap> _toMaps(List values) {
    return values
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
