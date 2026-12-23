/// Presentation metadata consumed by generated list/card pages.
class MetadataPresentation {
  const MetadataPresentation({this.title, this.subtitle, this.description, this.icon, this.status, this.metadata = const [], this.statistics = const []});
  final MetadataPresentationValue? title;
  final MetadataPresentationValue? subtitle;
  final MetadataPresentationValue? description;
  final String? icon;
  final MetadataPresentationStatus? status;
  final List<MetadataPresentationField> metadata;
  final List<MetadataPresentationStat> statistics;

  factory MetadataPresentation.fromJson(Map<String, dynamic> json) => MetadataPresentation(
    title: _value(json['title']),
    subtitle: _value(json['subtitle']),
    description: _value(json['description']),
    icon: json['icon']?.toString(),
    status: json['status'] is Map ? MetadataPresentationStatus.fromJson(Map<String, dynamic>.from(json['status'] as Map)) : null,
    metadata: _maps(json['metadata']).map(MetadataPresentationField.fromJson).toList(),
    statistics: _maps(json['statistics']).map(MetadataPresentationStat.fromJson).toList(),
  );

  Map<String, dynamic> toJson() => {
    if (title != null) 'title': title!.toJson(),
    if (subtitle != null) 'subtitle': subtitle!.toJson(),
    if (description != null) 'description': description!.toJson(),
    if (icon != null) 'icon': icon,
    if (status != null) 'status': status!.toJson(),
    if (metadata.isNotEmpty) 'metadata': metadata.map((item) => item.toJson()).toList(),
    if (statistics.isNotEmpty) 'statistics': statistics.map((item) => item.toJson()).toList(),
  };

  static MetadataPresentationValue? _value(dynamic value) {
    if (value is String) return MetadataPresentationValue(fields: [value]);
    if (value is Map) return MetadataPresentationValue.fromJson(Map<String, dynamic>.from(value));
    return null;
  }

  static List<Map<String, dynamic>> _maps(dynamic value) => value is List
      ? value.whereType<Map>().map(Map<String, dynamic>.from).toList()
      : const [];
}

class MetadataPresentationValue {
  const MetadataPresentationValue({this.fields = const [], this.separator = ' \u2022 ', this.fallback});
  final List<String> fields;
  final String separator;
  final String? fallback;

  factory MetadataPresentationValue.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'];
    return MetadataPresentationValue(
      fields: fields is List ? fields.map((item) => item.toString()).toList() : json['field'] == null ? const [] : [json['field'].toString()],
      separator: json['separator']?.toString() ?? ' \u2022 ',
      fallback: json['fallback']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'fields': fields, if (separator != ' \u2022 ') 'separator': separator, if (fallback != null) 'fallback': fallback};
}

class MetadataPresentationStatus {
  const MetadataPresentationStatus({required this.field, this.mapping = const {}});
  final String field;
  final Map<String, String> mapping;

  factory MetadataPresentationStatus.fromJson(Map<String, dynamic> json) {
    final mapping = json['mapping'];
    return MetadataPresentationStatus(
      field: json['field']?.toString() ?? '',
      mapping: mapping is Map ? mapping.map((key, value) => MapEntry(key.toString(), value.toString())) : const {},
    );
  }

  Map<String, dynamic> toJson() => {'field': field, if (mapping.isNotEmpty) 'mapping': mapping};
}

class MetadataPresentationField {
  const MetadataPresentationField({required this.field, required this.label, this.icon, this.color});
  final String field;
  final String label;
  final String? icon;
  final String? color;

  factory MetadataPresentationField.fromJson(Map<String, dynamic> json) => MetadataPresentationField(
    field: json['field']?.toString() ?? '',
    label: json['label']?.toString() ?? json['field']?.toString() ?? '',
    icon: json['icon']?.toString(),
    color: json['color']?.toString(),
  );

  Map<String, dynamic> toJson() => {'field': field, 'label': label, if (icon != null) 'icon': icon, if (color != null) 'color': color};
}

class MetadataPresentationStat {
  const MetadataPresentationStat({required this.label, required this.source, this.icon, this.color});
  final String label;
  final String source;
  final String? icon;
  final String? color;

  factory MetadataPresentationStat.fromJson(Map<String, dynamic> json) => MetadataPresentationStat(
    label: json['label']?.toString() ?? '',
    source: json['source']?.toString() ?? '',
    icon: json['icon']?.toString(),
    color: json['color']?.toString(),
  );

  Map<String, dynamic> toJson() => {'label': label, 'source': source, if (icon != null) 'icon': icon, if (color != null) 'color': color};
}
