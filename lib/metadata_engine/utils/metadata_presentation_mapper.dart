import '../models/module_metadata.dart';
import '../models/presentation_models.dart';

class MetadataPresentationMapper {
  const MetadataPresentationMapper._();

  static MetadataTableModel table({required ModuleMetadata metadata, required List<Map<String, dynamic>> records}) {
    final columns = metadata.schema.fields.where((f) => f.showInTable && !f.writeOnly).map((f) => MetadataTableColumn(field: f.name, label: f.label.isEmpty ? f.name : f.label, type: f.type)).toList(growable: false);
    return MetadataTableModel(
      columns: columns,
      rows: records
          .map((record) => Map<String, dynamic>.unmodifiable(record))
          .toList(growable: false),
    );
  }

  static MetadataFormModel form(ModuleMetadata metadata, {bool edit = false}) {
    final fields = metadata.schema.fields.where((f) => edit ? f.showInUpdate : f.showInCreate).map((f) {
      final json = f.toJson();
      final validation = <String, dynamic>{...f.validations};
      for (final rule in f.validation.whereType<Map>()) {
        if (rule['type'] != null && rule['value'] != null) validation[rule['type'].toString()] = rule['value'];
      }
      if (edit ? f.requiredOnUpdate : f.requiredOnCreate) validation['required'] = true;
      return {...json, 'validations': validation, 'type': f.type == 'uuid' ? 'string' : f.type};
    }).toList(growable: false);
    return MetadataFormModel(entityName: metadata.title, json: {'entityName': metadata.title, 'sections': metadata.schema.sections.map((s) => s.toJson()).toList(), 'fields': fields});
  }

  static MetadataViewModel view(ModuleMetadata metadata) => MetadataViewModel(title: metadata.title, fields: metadata.schema.fields.where((f) => f.showInDetail && !f.writeOnly).map((f) => MetadataViewField(field: f.name, label: f.label.isEmpty ? f.name : f.label, type: f.type)).toList(growable: false));
}
