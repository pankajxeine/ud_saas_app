import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';

final EntityMeta categoryFormMeta = entityMetaFromJson({
  'entityName': 'Catalog category',
  'fields': [
    {
      'name': 'category_id',
      'label': 'Category ID',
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
      'name': 'category_code',
      'label': 'Category code',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {
      'name': 'name',
      'label': 'Category name',
      'type': 'text',
      'validationRules': {'required': true},
    },
    {'name': 'sort_order', 'label': 'Sort order', 'type': 'number'},
    {'name': 'is_active', 'label': 'Active', 'type': 'boolean'},
    {'name': 'description', 'label': 'Description', 'type': 'textarea'},
  ],
});
