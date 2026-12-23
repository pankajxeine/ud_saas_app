import 'package:reactive_forms/reactive_forms.dart';
import 'entity_grid_layout.dart';

enum EntityFieldType {
  text,
  email,
  password,
  phone,
  number,
  currency,
  boolean,
  date,
  time,
  dateRange,
  select,
  multiselect,
  textarea,
  slider,
  group,
  array,
  custom,
  reference,
  jsonFile,
}

/// Select option with separate display label and API value.
class FieldOption<T> {
  const FieldOption({
    required this.label,
    required this.value,
    this.disabled = false,
    this.metadata = const {},
  });

  final String label;
  final T value;
  final bool disabled;
  final Map<String, dynamic> metadata;

  factory FieldOption.fromJson(dynamic json) {
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);

      return FieldOption<T>(
        label: map['label']?.toString() ?? map['value']?.toString() ?? '',
        value: map['value'] as T,
        disabled: map['disabled'] == true,
        metadata: map['metadata'] is Map
            ? Map<String, dynamic>.from(map['metadata'])
            : const {},
      );
    }

    return FieldOption<T>(label: json.toString(), value: json as T);
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'value': value,
    'disabled': disabled,
    if (metadata.isNotEmpty) 'metadata': metadata,
  };
}

/// Simple condition for visibility or enabled state.
///
/// Supported:
/// {"field":"type","equals":"physical"}
/// {"field":"type","notEquals":"service"}
/// {"field":"notes","isEmpty":true}

class FieldCondition {
  const FieldCondition({
    required this.field,
    this.equals,
    this.notEquals,
    this.isEmpty,
    this.isNotEmpty,
  });

  final String field;
  final dynamic equals;
  final dynamic notEquals;
  final bool? isEmpty;
  final bool? isNotEmpty;

  factory FieldCondition.fromJson(Map<String, dynamic> json) {
    return FieldCondition(
      field: json['field'] as String,
      equals: json['equals'],
      notEquals: json['notEquals'],
      isEmpty: json['isEmpty'] as bool?,
      isNotEmpty: json['isNotEmpty'] as bool?,
    );
  }

  bool evaluate(FormGroup form) {
    final value = _resolvePath(form, field);

    if (value == _notFound) return false;

    if (equals != null && value != equals) return false;
    if (notEquals != null && value == notEquals) return false;

    if (isEmpty == true && !_isEmpty(value)) return false;
    if (isNotEmpty == true && _isEmpty(value)) return false;

    return true;
  }

  static const Object _notFound = Object();

  static dynamic _resolvePath(AbstractControl<dynamic> root, String path) {
    dynamic current = root;

    for (final segment in path.split('.')) {
      if (current is FormGroup) {
        if (!current.controls.containsKey(segment)) {
          return _notFound;
        }
        current = current.control(segment);
      } else if (current is FormArray) {
        final index = int.tryParse(segment);
        if (index == null || index < 0 || index >= current.controls.length) {
          return _notFound;
        }
        current = current.controls[index];
      } else {
        return _notFound;
      }
    }

    return current is AbstractControl ? current.value : current;
  }

  static bool _isEmpty(dynamic value) {
    if (value == null) return true;
    if (value is String) return value.trim().isEmpty;
    if (value is Iterable) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    return false;
  }
}

class FieldMeta<T> {
  const FieldMeta({
    required this.name,
    required this.label,
    required this.type,
    this.widget,
    this.editable = true,
    this.initialValue,
    this.placeholder,
    this.helpText,
    this.maxLength,
    this.options = const [],
    this.validationRules = const {},
    this.asyncValidationRules = const [],
    this.groupValidationRules = const {},
    this.arrayValidationRules = const {},
    this.features = const {},
    this.layout = const FieldLayoutMeta(),
    this.fields = const [],
    this.visibleWhen,
    this.enabledWhen,
    this.itemMeta,
    this.section,

    // New reference configuration
    this.reference,
  });

  final String name;
  final String label;
  final EntityFieldType type;
  final String? widget;
  final bool editable;
  final T? initialValue;

  final String? placeholder;
  final String? helpText;
  final int? maxLength;

  final List<FieldOption<dynamic>> options;
  final Map<String, dynamic> validationRules;
  final List<Map<String, dynamic>> asyncValidationRules;
  final Map<String, dynamic> groupValidationRules;
  final Map<String, dynamic> arrayValidationRules;

  final FieldLayoutMeta layout;

  final List<FieldMeta<dynamic>> fields;
  final FieldMeta<dynamic>? itemMeta;
  final Map<String, dynamic> features;

  final FieldCondition? visibleWhen;
  final FieldCondition? enabledWhen;

  final String? section;

  // Reference field configuration
  final ReferenceMeta? reference;

  bool get isRequired => validationRules['required'] == true;

  bool get isGroup => type == EntityFieldType.group;

  bool get isArray => type == EntityFieldType.array;

  bool get isBoolean => type == EntityFieldType.boolean;

  bool get isReference => type == EntityFieldType.reference;

  bool get isContainer => isGroup || isArray;

  bool get hasItemMeta => itemMeta != null;

  bool isVisible(FormGroup form) => visibleWhen?.evaluate(form) ?? true;

  bool isEnabled(FormGroup form) => enabledWhen?.evaluate(form) ?? true;
}

/// Configuration for a reference field.
///
/// Example:
/// "reference": {
///   "table": "crm_account",
///   "column": "account_id",
///   "lookup": {
///     "strategy": "remote",
///     "endpoint": "/crm_account",
///     "displayField": "name",
///     "valueField": "account_id"
///   }
/// }
class ReferenceMeta {
  const ReferenceMeta({
    this.table,
    this.column,
    this.responseField,
    required this.lookup,
  });

  final String? table;

  /// Database/API column that stores the selected reference ID.
  final String? column;

  /// Path to the related object or list in the original API response.
  final String? responseField;

  final ReferenceLookupMeta lookup;

  factory ReferenceMeta.fromJson(Map<String, dynamic> json) {
    return ReferenceMeta(
      table: json['table']?.toString(),
      column: json['column']?.toString(),
      responseField: json['responseField']?.toString(),
      lookup: ReferenceLookupMeta.fromJson(
        Map<String, dynamic>.from(json['lookup'] ?? {}),
      ),
    );
  }
}

/// Lookup configuration for a reference field.
class ReferenceLookupMeta {
  const ReferenceLookupMeta({
    this.strategy = 'remote',
    required this.endpoint,
    this.displayField = 'name',
    this.valueField = 'id',
    this.loadMode = 'all',
    this.preload = false,
    this.cache = true,
    this.cacheDurationSeconds = 1800,
    this.search = const ReferenceSearchMeta(),
    this.ui = const ReferenceUiMeta(),
    this.queryParameters = const {},
    this.dependsOn = const [],
    this.filterParameters = const {},
    this.detailEndpoint,
  });

  /// remote, local, static
  final String strategy;

  final String endpoint;

  /// Field displayed in autocomplete.
  final String displayField;

  /// Field stored in the FormControl.
  final String valueField;

  /// all or search
  final String loadMode;

  /// Load lookup when the form initializes.
  final bool preload;

  /// Use shared LookupRepository cache.
  final bool cache;

  final int cacheDurationSeconds;

  final ReferenceSearchMeta search;

  final ReferenceUiMeta ui;

  /// Additional fixed API query parameters.
  final Map<String, dynamic> queryParameters;

  /// Form controls that must have values before lookup requests are made.
  final List<String> dependsOn;

  /// Maps endpoint query parameter names to form control paths.
  final Map<String, String> filterParameters;

  /// Optional endpoint for resolving an existing selected ID.
  /// Example: /crm_account/{id}
  final String? detailEndpoint;

  factory ReferenceLookupMeta.fromJson(Map<String, dynamic> json) {
    return ReferenceLookupMeta(
      strategy: json['strategy']?.toString() ?? 'remote',
      endpoint: json['endpoint']?.toString() ?? '',
      displayField: json['displayField']?.toString() ?? 'name',
      valueField: json['valueField']?.toString() ?? 'id',
      loadMode: json['loadMode']?.toString() ?? 'all',
      preload: json['preload'] == true,
      cache: json['cache'] != false,
      cacheDurationSeconds:
          (json['cacheDurationSeconds'] as num?)?.toInt() ?? 1800,
      search: ReferenceSearchMeta.fromJson(
        Map<String, dynamic>.from(json['search'] ?? {}),
      ),
      ui: ReferenceUiMeta.fromJson(Map<String, dynamic>.from(json['ui'] ?? {})),
      queryParameters: json['queryParameters'] is Map
          ? Map<String, dynamic>.from(json['queryParameters'])
          : const {},
      dependsOn: json['dependsOn'] is List
          ? (json['dependsOn'] as List)
                .map((item) => item.toString())
                .toList(growable: false)
          : const [],
      filterParameters: json['filterParameters'] is Map
          ? (json['filterParameters'] as Map).map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : const {},
      detailEndpoint: json['detailEndpoint']?.toString(),
    );
  }
}

/// Remote search configuration.
class ReferenceSearchMeta {
  const ReferenceSearchMeta({
    this.enabled = false,
    this.queryParameter = 'search',
    this.minCharacters = 2,
    this.pageSize = 20,
  });

  final bool enabled;
  final String queryParameter;
  final int minCharacters;
  final int pageSize;

  factory ReferenceSearchMeta.fromJson(Map<String, dynamic> json) {
    return ReferenceSearchMeta(
      enabled: json['enabled'] == true,
      queryParameter: json['queryParameter']?.toString() ?? 'search',
      minCharacters: (json['minCharacters'] as num?)?.toInt() ?? 2,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
    );
  }
}

/// Reference autocomplete UI configuration.
class ReferenceUiMeta {
  const ReferenceUiMeta({
    this.widget = 'autocomplete',
    this.placeholder,
    this.loadingText = 'Loading...',
    this.emptyText = 'No records found',
    this.allowClear = true,
    this.showDescription = false,
  });

  final String widget;
  final String? placeholder;
  final String loadingText;
  final String emptyText;
  final bool allowClear;
  final bool showDescription;

  factory ReferenceUiMeta.fromJson(Map<String, dynamic> json) {
    return ReferenceUiMeta(
      widget: json['widget']?.toString() ?? 'autocomplete',
      placeholder: json['placeholder']?.toString(),
      loadingText: json['loadingText']?.toString() ?? 'Loading...',
      emptyText: json['emptyText']?.toString() ?? 'No records found',
      allowClear: json['allowClear'] != false,
      showDescription: json['showDescription'] == true,
    );
  }
}
