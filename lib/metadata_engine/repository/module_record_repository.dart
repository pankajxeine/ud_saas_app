import 'package:ud_sass_app/core/api/rest_api.dart';

import '../models/module_metadata.dart';

/// Paged response used by metadata-driven entity list pages.
class ModulePageResult {
  const ModulePageResult({required this.items, required this.total});

  final List<Map<String, dynamic>> items;
  final int total;
}

/// Generic CRUD repository contract.
///
/// Implementations must resolve the API operation from module metadata.
/// No module-specific endpoints should be hardcoded here.
abstract interface class ModuleRecordRepository {
  Future<ModulePageResult> list({
    required ModuleMetadata metadata,
    required int page,
    required int pageSize,
    String? search,
    Map<String, dynamic> filters = const {},
  });

  Future<Map<String, dynamic>> detail({
    required ModuleMetadata metadata,
    required String id,
  });

  Future<void> create({
    required ModuleMetadata metadata,
    required Map<String, dynamic> data,
  });

  Future<void> update({
    required ModuleMetadata metadata,
    required String id,
    required Map<String, dynamic> data,
  });

  Future<void> delete({required ModuleMetadata metadata, required String id});
}

/// REST implementation for metadata-driven CRUD operations.
///
/// API path, method and enabled status are resolved from:
/// metadata.schema.api.
///
/// Tenant headers are optional. The backend must independently validate
/// tenant access using the authenticated user and authorization context.
class RestModuleRecordRepository implements ModuleRecordRepository {
  RestModuleRecordRepository({required this.api, this.tenantId});

  final RestApi api;
  final String? tenantId;

  // ---------------------------------------------------------------------------
  // LIST
  // ---------------------------------------------------------------------------

  @override
  Future<ModulePageResult> list({
    required ModuleMetadata metadata,
    required int page,
    required int pageSize,
    String? search,
    Map<String, dynamic> filters = const {},
  }) async {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Must be greater than zero.');
    }

    if (pageSize < 1) {
      throw ArgumentError.value(
        pageSize,
        'pageSize',
        'Must be greater than zero.',
      );
    }

    // Filters are added first so they cannot override reserved parameters.
    final query = <String, dynamic>{
      ...filters,
      'page': page,
      'pageSize': pageSize,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final response = await _request(metadata, 'list', query: query);

    return _parsePageResult(response);
  }

  // ---------------------------------------------------------------------------
  // DETAIL
  // ---------------------------------------------------------------------------

  @override
  Future<Map<String, dynamic>> detail({
    required ModuleMetadata metadata,
    required String id,
  }) async {
    _validateId(id);

    final response = await _request(metadata, 'detail', id: id);

    return _parseObject(response);
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  @override
  Future<void> create({
    required ModuleMetadata metadata,
    required Map<String, dynamic> data,
  }) async {
    if (data.isEmpty) {
      throw ArgumentError('Create data cannot be empty.');
    }

    await _request(metadata, 'create', body: data);
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  @override
  Future<void> update({
    required ModuleMetadata metadata,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    _validateId(id);

    if (data.isEmpty) {
      throw ArgumentError('Update data cannot be empty.');
    }

    await _request(metadata, 'update', id: id, body: data);
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  @override
  Future<void> delete({
    required ModuleMetadata metadata,
    required String id,
  }) async {
    _validateId(id);

    await _request(metadata, 'delete', id: id);
  }

  // ---------------------------------------------------------------------------
  // COMMON REQUEST
  // ---------------------------------------------------------------------------

  Future<dynamic> _request(
    ModuleMetadata metadata,
    String operation, {
    String? id,
    Map<String, dynamic>? query,
    dynamic body,
  }) async {
    final apiConfig = metadata.schema.api;

    if (apiConfig == null) {
      throw StateError(
        'API configuration is missing for module "${metadata.schema.entity}".',
      );
    }

    final apiOperation = apiConfig.getOperation(operation);

    if (apiOperation == null) {
      throw StateError(
        'API operation "$operation" is not configured for '
        '"${metadata.schema.entity}".',
      );
    }

    if (apiOperation.enabled != true) {
      throw StateError(
        'API operation "$operation" is disabled for '
        '"${metadata.schema.entity}".',
      );
    }

    final configuredPath = apiOperation.path?.trim();

    if (configuredPath == null || configuredPath.isEmpty) {
      throw StateError('API path is missing for operation "$operation".');
    }

    final path = _resolvePath(configuredPath, id: id, operation: operation);

    final method = _resolveMethod(operation, apiOperation.effectiveMethod);

    final headers = <String, String>{
      if (tenantId != null && tenantId!.trim().isNotEmpty)
        'x-tenant-id': tenantId!.trim(),
    };

    final response = await api.requestWithResponse<dynamic>(
      endpointPath: path,
      method: method,
      queryParams: query,
      body: body,
      headers: headers,
    );

    final statusCode = response.statusCode ?? 500;

    if (statusCode < 200 || statusCode >= 300) {
      final message = _extractErrorMessage(response.data);

      throw StateError(
        message ??
            'API operation "$operation" failed with HTTP status '
                '$statusCode.',
      );
    }

    _validateResponse(operation, response.data);

    return response.data;
  }

  // ---------------------------------------------------------------------------
  // PATH RESOLUTION
  // ---------------------------------------------------------------------------

  /// Resolves a record ID in a metadata-defined API path.
  ///
  /// Supported formats:
  ///   /module/{module_id}
  ///   /module/:module_id
  ///
  /// A single record ID is expected for detail/update/delete operations.
  /// Multiple placeholders are rejected instead of silently assigning the
  /// same ID to unrelated path parameters.
  String _resolvePath(String path, {required String operation, String? id}) {
    final placeholderPattern = RegExp(
      r'\{([^{}]+)\}|:([A-Za-z_][A-Za-z0-9_]*)',
    );

    final matches = placeholderPattern.allMatches(path).toList();

    if (matches.isEmpty) {
      if (id != null) {
        throw StateError(
          'API path for "$operation" does not contain a record ID '
          'placeholder: $path',
        );
      }

      return path;
    }

    if (id == null || id.isEmpty) {
      throw StateError('Record ID is required for API operation "$operation".');
    }

    if (matches.length > 1) {
      throw StateError(
        'API path for "$operation" contains multiple path parameters. '
        'This repository currently supports one record ID parameter: $path',
      );
    }

    final encodedId = Uri.encodeComponent(id);

    return path.replaceRange(matches.first.start, matches.first.end, encodedId);
  }

  // ---------------------------------------------------------------------------
  // HTTP METHOD RESOLUTION
  // ---------------------------------------------------------------------------

  String _resolveMethod(String operation, String? configuredMethod) {
    final method = configuredMethod?.trim().toUpperCase();

    if (method != null && method.isNotEmpty) {
      const allowedMethods = {'GET', 'POST', 'PUT', 'PATCH', 'DELETE'};

      if (!allowedMethods.contains(method)) {
        throw StateError('Unsupported HTTP method "$method" for "$operation".');
      }

      return method;
    }

    // Defaults are used only when the metadata does not specify a method.
    return switch (operation) {
      'list' || 'detail' => 'GET',
      'create' => 'POST',
      'update' => 'PUT',
      'delete' => 'DELETE',
      _ => throw StateError('Unsupported API operation "$operation".'),
    };
  }

  // ---------------------------------------------------------------------------
  // RESPONSE VALIDATION
  // ---------------------------------------------------------------------------

  void _validateResponse(String operation, dynamic responseData) {
    if (responseData is! Map) return;

    final status = responseData['status'];
    final success = responseData['success'];
    final error = responseData['error'];

    final failedStatus =
        status == false ||
        (status is String &&
            const {'false', 'error', 'failed'}.contains(status.toLowerCase()));

    final failedSuccess = success == false;

    final hasError = error != null && error.toString().trim().isNotEmpty;

    if (failedStatus || failedSuccess || hasError) {
      throw StateError(
        _extractErrorMessage(responseData) ??
            'API operation "$operation" failed.',
      );
    }
  }

  String? _extractErrorMessage(dynamic responseData) {
    if (responseData is! Map) return null;

    final message =
        responseData['message'] ??
        responseData['error'] ??
        responseData['detail'];

    if (message != null && message.toString().trim().isNotEmpty) {
      return message.toString();
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // RESPONSE BODY
  // ---------------------------------------------------------------------------

  /// Unwraps common API response envelopes without repeatedly unwrapping
  /// ordinary business objects that happen to contain a `data` field.
  dynamic _unwrapBody(dynamic value) {
    var current = value;

    for (var i = 0; i < 3; i++) {
      if (current is! Map) break;

      final hasBody = current.containsKey('body');
      final hasData = current.containsKey('data');

      if (!hasBody && !hasData) break;

      final isEnvelope =
          current.containsKey('status') ||
          current.containsKey('success') ||
          current.containsKey('message') ||
          current.containsKey('error') ||
          current.containsKey('meta') ||
          current.length == 1;

      if (!isEnvelope) break;

      final next = hasBody ? current['body'] : current['data'];

      if (next == null) break;

      current = next;
    }

    return current;
  }

  // ---------------------------------------------------------------------------
  // PAGE PARSING
  // ---------------------------------------------------------------------------

  ModulePageResult _parsePageResult(dynamic response) {
    final body = _unwrapBody(response);

    dynamic items;
    dynamic totalValue;

    if (body is List) {
      items = body;
    } else if (body is Map) {
      items =
          body['items'] ??
          body['results'] ??
          body['rows'] ??
          body['records'] ??
          body['data'] ??
          const [];

      totalValue =
          body['total'] ??
          body['count'] ??
          body['totalCount'] ??
          body['total_count'] ??
          _nestedTotal(body);
    } else {
      items = const [];
    }

    final records = _parseRecords(items);

    final total = _parseInt(totalValue) ?? records.length;

    return ModulePageResult(
      items: records,
      total: total < 0 ? records.length : total,
    );
  }

  List<Map<String, dynamic>> _parseRecords(dynamic value) {
    if (value is! List) return const [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  dynamic _nestedTotal(Map body) {
    final pagination = body['pagination'];

    if (pagination is Map) {
      return pagination['total'] ?? pagination['count'];
    }

    final meta = body['meta'];

    if (meta is Map) {
      return meta['total'] ?? meta['count'];
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // OBJECT PARSING
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _parseObject(dynamic response) {
    final body = _unwrapBody(response);

    if (body is! Map) {
      throw StateError(
        'Expected an object response but received '
        '${body.runtimeType}.',
      );
    }

    return Map<String, dynamic>.from(body);
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  void _validateId(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Record ID cannot be empty.');
    }
  }

  int? _parseInt(dynamic value) {
    if (value is int) return value;

    if (value is num) return value.toInt();

    if (value is String) return int.tryParse(value);

    return null;
  }
}
