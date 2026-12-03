import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';

final EntityMeta catalogModuleFormMeta = entityMetaFromJson({
  'entityName': 'Catalog module',
  'fields': [
    {
      'name': 'module_id',
      'label': 'Module ID',
      'type': 'text',
      'editable': false,
    },
    {
      'name': 'application_id',
      'label': 'Application',
      'type': 'reference',
      'validationRules': {'required': true},
      'reference': {
        'table': 'application',
        'column': 'application_id',
        'responseField': 'application',
        'lookup': {
          'strategy': 'remote',
          'endpoint': '/application',
          'displayField': 'name',
          'valueField': 'application_id',
          'loadMode': 'all',
          'preload': true,
          'cache': true,
        },
      },
    },
    {
      'name': 'category_id',
      'label': 'Category',
      'type': 'reference',
      'reference': {
        'table': 'module_category',
        'column': 'category_id',
        'responseField': 'category',
        'lookup': {
          'strategy': 'remote',
          'endpoint': '/module_category',
          'displayField': 'name',
          'valueField': 'category_id',
          'loadMode': 'all',
          'cache': true,
          'dependsOn': ['application_id'],
          'filterParameters': {'application_id': 'application_id'},
        },
      },
    },
    {
      'name': 'module_code',
      'label': 'Module code',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {
      'name': 'name',
      'label': 'Module name',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {'name': 'is_core', 'label': 'Core module', 'type': 'boolean'},
    {'name': 'is_active', 'label': 'Active', 'type': 'boolean'},
    {'name': 'description', 'label': 'Description', 'type': 'textarea'},
  ],
});
