typedef AssociationFields = Map<String, AssociationConfig>;

class AssociationConfig {
  final List<String>? fields;
  final AssociationFields? associations;

  const AssociationConfig({this.fields, this.associations});
}

class ApiEndpointBuilder {
  ApiEndpointBuilder._();

  /// GET collection URL with pagination, filters and field projections.
  static String get(
    String path, {
    int page = 1,
    int limit = 20,
    required List<String> fields,
    Map<String, dynamic>? filters,
    AssociationFields? associations,
  }) {
    return _buildUrl(
      path,
      query: {
        'page': page,
        'limit': limit,
        if (filters != null) ...filters,
        ..._fieldsQuery(root: fields, associations: associations),
      },
    );
  }

  /// GET individual record URL with field projections.
  static String getById(
    String path,
    String id, {
    required List<String> fields,
    AssociationFields? associations,
  }) {
    return _buildUrl(
      _idPath(path, id),
      query: _fieldsQuery(root: fields, associations: associations),
    );
  }

  /// PUT individual record URL.
  static String put(String path, String id) {
    return _idPath(path, id);
  }

  /// DELETE individual record URL.
  static String delete(String path, String id) {
    return _idPath(path, id);
  }

  /// POST collection URL.
  static String post(String path) => path;

  // ==================================================
  // URL helpers
  // ==================================================

  static String _idPath(String path, String id) {
    return '$path/${Uri.encodeComponent(id)}';
  }

  static String _buildUrl(String path, {Map<String, dynamic>? query}) {
    if (query == null || query.isEmpty) return path;

    final uri = Uri.parse(path);

    return uri
        .replace(
          queryParameters: {
            for (final entry in query.entries)
              if (entry.value != null) entry.key: entry.value.toString(),
          },
        )
        .toString();
  }

  // ==================================================
  // Field projection helpers
  // ==================================================

  static Map<String, dynamic> _fieldsQuery({
    required List<String> root,
    AssociationFields? associations,
  }) {
    final query = <String, dynamic>{
      if (root.isNotEmpty) 'fields[root]': root.join(','),
    };

    if (associations != null) {
      _appendAssociationFields(query, associations);
    }

    return query;
  }

  /// Recursively builds association field projections.
  ///
  /// Example:
  /// catalogModuleNavigation.catalogNavigationSurface
  static void _appendAssociationFields(
    Map<String, dynamic> query,
    AssociationFields associations, {
    String parent = '',
  }) {
    for (final entry in associations.entries) {
      final associationName = entry.key;
      final config = entry.value;

      final associationPath = parent.isEmpty
          ? associationName
          : '$parent.$associationName';

      final fields = config.fields;

      if (fields != null && fields.isNotEmpty) {
        query['fields[$associationPath]'] = fields.join(',');
      }

      final nestedAssociations = config.associations;

      if (nestedAssociations != null && nestedAssociations.isNotEmpty) {
        _appendAssociationFields(
          query,
          nestedAssociations,
          parent: associationPath,
        );
      }
    }
  }
}
