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

final EntityMeta moduleNavigationFormMeta = entityMetaFromJson({
  "entityName": "Navigation",
  "fields": [
    {
      "name": "navigation_code",
      "label": "Navigation Code",
      "type": "text",
      "placeholder": "e.g. data_access_log",
      "helpText": "Unique navigation identifier within the application.",
      "validationRules": {"required": true, "minLength": 2, "maxLength": 100},
    },
    {
      "name": "label",
      "label": "Navigation Label",
      "type": "text",
      "placeholder": "e.g. Data Access Log",
      "validationRules": {"required": true, "minLength": 2, "maxLength": 150},
    },
    {
      "name": "localization_key",
      "label": "Localization Key",
      "type": "text",
      "editable": true,
      "maxLength": 150,
      "placeholder": "e.g. data_access_log",
      "helpText":
          "Translation key used to display localized navigation labels.",
    },
    {
      "name": "section_code",
      "label": "Navigation Section",
      "type": "text",
      "placeholder": "e.g. audit",
      "helpText": "Groups this navigation entry into a logical section.",
    },
    {
      "name": "path",
      "label": "Route Path",
      "type": "text",
      "editable": true,
      "maxLength": 255,
      "placeholder": "/data_access_log",
      "validationRules": {"required": true, "maxLength": 255},
    },
    {
      "name": "page_type",
      "label": "Page Type",
      "type": "select",
      "section": "routing",
      "editable": true,
      "initialValue": "dynamic",
      "options": [
        {"value": "dynamic", "label": "Dynamic"},
        {"value": "static", "label": "Static"},
        {"value": "external", "label": "External"},
      ],
      "validationRules": {"required": true},
    },
    {
      "name": "icon",
      "label": "Navigation Icon",
      "type": "text",
      "editable": true,
      "placeholder": "e.g. shield-check",
      "helpText": "Lucide icon name used by the navigation UI.",
      "colSpan": 6,
      "features": {"showClearButton": true},
    },
    {
      "name": "is_enabled",
      "label": "Enabled",
      "type": "boolean",
      "editable": true,
      "initialValue": true,
    },
    {
      "name": "requires_auth",
      "label": "Requires Authentication",
      "type": "boolean",

      "editable": true,
      "initialValue": true,
      "helpText": "Whether users must be authenticated to access this page.",
      "colSpan": 6,
    },
    {
      "name": "catalogNavigationSurface",
      "label": "Surfaces Configuration",
      "type": "array",
      "helpText":
          "Choose which application surfaces display this navigation item.",
      "itemMeta": {
        "name": "surface",
        "label": "Navigation Surface",
        "type": "group",
        "fields": [
          {
            "name": "surface_code",
            "label": "Surface Code",
            "type": "text",
            "placeholder": "e.g. web",
            "validationRules": {
              "required": true,
              "minLength": 2,
              "maxLength": 100,
            },
          },
          {
            "name": "is_visible",
            "label": "Visible",
            "type": "boolean",
            "initialValue": true,
          },
        ],
      },
    },
  ],
});

final EntityMeta moduleFeatureFormMeta = entityMetaFromJson({
  'entityName': 'Module feature',
  'fields': [
    // {
    //   'name': 'module_id',
    //   'label': 'Module',
    //   'type': 'reference',
    //   'validationRules': {'required': true},
    //   'reference': {
    //     'table': 'module',
    //     'column': 'module_id',
    //     'responseField': 'module',
    //     'lookup': {
    //       'strategy': 'remote',
    //       'endpoint': '/module',
    //       'displayField': 'name',
    //       'valueField': 'module_id',
    //       'loadMode': 'all',
    //       'cache': true,
    //     },
    //   },
    // },
    {
      'name': 'feature_code',
      'label': 'Feature code',
      'type': 'text',
      'placeholder': 'e.g. advanced_reporting',
      'validationRules': {'required': true, 'minLength': 2, 'maxLength': 100},
    },
    {
      'name': 'name',
      'label': 'Feature name',
      'type': 'text',
      'validationRules': {'required': true, 'minLength': 2, 'maxLength': 150},
    },
    {
      'name': 'description',
      'label': 'Description',
      'type': 'textarea',
      'maxLength': 500,
    },
    {
      'name': 'config',
      'label': 'Configuration',
      'type': 'textarea',
      'helpText': 'Optional feature configuration or JSON value.',
    },
    {
      'name': 'notify',
      'label': 'Notification mode',
      'type': 'select',
      'initialValue': 'hard',
      'options': [
        {'value': 'hard', 'label': 'Hard'},
        {'value': 'soft', 'label': 'Soft'},
      ],
      'validationRules': {'required': true},
    },
    {
      'name': 'overage_allowed',
      'label': 'Overage allowed',
      'type': 'boolean',
      'initialValue': false,
    },
    {
      'name': 'is_active',
      'label': 'Active',
      'type': 'boolean',
      'initialValue': true,
    },
    {
      'name': 'sort_order',
      'label': 'Sort order',
      'type': 'number',
      'initialValue': 0,
      'validationRules': {'min': 0},
    },
  ],
});
