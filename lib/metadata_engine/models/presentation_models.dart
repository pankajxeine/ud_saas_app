import 'package:equatable/equatable.dart';

class MetadataTableColumn extends Equatable {
  const MetadataTableColumn({required this.field, required this.label, required this.type, this.readOnly = true});
  final String field;
  final String label;
  final String type;
  final bool readOnly;
  @override List<Object?> get props => [field, label, type, readOnly];
}

class MetadataTableModel extends Equatable {
  const MetadataTableModel({required this.columns, required this.rows});
  final List<MetadataTableColumn> columns;
  final List<Map<String, dynamic>> rows;
  @override List<Object?> get props => [columns, rows];
}

class MetadataFormModel extends Equatable {
  const MetadataFormModel({required this.entityName, required this.json});
  final String entityName;
  final Map<String, dynamic> json;
  @override List<Object?> get props => [entityName, json];
}

class MetadataViewModel extends Equatable {
  const MetadataViewModel({required this.title, required this.fields});
  final String title;
  final List<MetadataViewField> fields;
  @override List<Object?> get props => [title, fields];
}

class MetadataViewField extends Equatable {
  const MetadataViewField({required this.field, required this.label, required this.type});
  final String field;
  final String label;
  final String type;
  @override List<Object?> get props => [field, label, type];
}
