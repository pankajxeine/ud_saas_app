import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';

final EntityMeta metadataModuleFormMeta = entityMetaFromJson({
  'entityName': 'Metadata Module',
  'fields': [
    {
      'name': 'module_id',
      'label': 'Module ID',
      'type': 'text',
      'editable': false,
    },
    {
      'name': 'module_code',
      'label': 'Module Code',
      'type': 'text',
      'validationRules': {'required': true, 'maxLength': 100},
    },
    {
      'name': 'module_name',
      'label': 'Module Name',
      'type': 'text',
      'validationRules': {'required': true, 'maxLength': 150},
    },
    {
      'name': 'api_base_path',
      'label': 'API Base Path',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {
      'name': 'icon',
      'label': 'Icon',
      'type': 'text',
      'description': 'Icon name used for module navigation.',
    },
    {'name': 'description', 'label': 'Description', 'type': 'textarea'},
    {
      'name': 'schema_name',
      'label': 'Schema Name',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {
      'name': 'table_name',
      'label': 'Table Name',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {
      'name': 'current_version',
      'label': 'Schema Version',
      "type": "jsonFile",
      "widget": "jsonFile",
      'validationRules': {'required': true},
    },
    {'name': 'is_active', 'label': 'Active', 'type': 'boolean'},
  ],
});
