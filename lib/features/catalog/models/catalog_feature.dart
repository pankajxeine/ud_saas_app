import '../utils/utils.dart';

class CatalogFeature {
  final String? featureId;
  final String featureCode;
  final String name;
  final String? description;
  final String kind;
  final String? unit;
  final JsonMap? defaultValue;
  final String resetPeriod;
  final String enforcement;
  final bool overageAllowed;
  final bool isActive;
  final int sortOrder;

  const CatalogFeature({
    this.featureId,
    required this.featureCode,
    required this.name,
    this.description,
    required this.kind,
    this.unit,
    this.defaultValue,
    this.resetPeriod = 'never',
    this.enforcement = 'hard',
    this.overageAllowed = false,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory CatalogFeature.fromJson(JsonMap j) => CatalogFeature(
    featureId: readString(j, 'feature_id', 'featureId').isEmpty
        ? null
        : readString(j, 'feature_id', 'featureId'),
    featureCode: readString(j, 'feature_code', 'featureCode'),
    name: readString(j, 'name'),
    description: readString(j, 'description'),
    kind: readString(j, 'kind'),
    unit: readString(j, 'unit').isEmpty ? null : readString(j, 'unit'),
    defaultValue: j['default_value'] is Map
        ? Map<String, dynamic>.from(j['default_value'] as Map)
        : null,
    resetPeriod: readString(j, 'reset_period').isEmpty
        ? 'never'
        : readString(j, 'reset_period'),
    enforcement: readString(j, 'enforcement').isEmpty
        ? 'hard'
        : readString(j, 'enforcement'),
    overageAllowed: readBool(j, 'overage_allowed', fallback: false),
    isActive: readBool(j, 'is_active'),
    sortOrder: readInt(j, 'sort_order'),
  );

  JsonMap toJson() => {
    if (featureId != null) 'feature_id': featureId,
    'feature_code': featureCode,
    'name': name,
    'description': description,
    'kind': kind,
    'unit': unit,
    'default_value': defaultValue,
    'reset_period': resetPeriod,
    'enforcement': enforcement,
    'overage_allowed': overageAllowed,
    'is_active': isActive,
    'sort_order': sortOrder,
  };
}
