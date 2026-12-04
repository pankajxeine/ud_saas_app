import 'package:flutter/widgets.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../api/api.dart';
import '../../config/environment.dart';
import '../../lookup/lookup_respository.dart';

import '../models/entity_meta.dart';
import '../models/field_meta.dart';

import '../widgets/input_text_field.dart';
import '../widgets/input_boolean_field.dart';
import '../widgets/input_select_field.dart';
import '../widgets/input_multiselect_field.dart';
import '../widgets/input_number_field.dart';
import '../widgets/reference_field.dart';
import '../widgets/reactive_field_layout.dart';
import '../widgets/json_file_picker_field.dart';

import 'entity_field_widget_builder.dart';

class EntityFieldWidgetRegistry {
  EntityFieldWidgetRegistry({
    Map<String, EntityFieldWidgetBuilder>? builders,
    this.lookupRepository,
  }) : _builders = {} {
    _builders
      ..addAll(_defaultBuilders())
      ..addAll({
        for (final MapEntry<String, EntityFieldWidgetBuilder> entry
            in (builders ?? <String, EntityFieldWidgetBuilder>{}).entries)
          _normalizeWidgetName(entry.key): entry.value,
      });
  }

  final Map<String, EntityFieldWidgetBuilder> _builders;

  final LookupRepository? lookupRepository;

  LookupRepository? _resolvedLookupRepository;

  LookupRepository get _referenceRepository =>
      lookupRepository ??
      (_resolvedLookupRepository ??= _createDefaultLookupRepository());

  Widget build({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    final widgetName = _resolveWidgetName(field);

    final builder = _builders[widgetName];

    if (builder == null) {
      return _UnsupportedFieldWidget(field: field, widgetName: widgetName);
    }

    return builder(
      context: context,
      field: field,
      form: form,
      control: control,
      mode: mode,
    );
  }

  String _resolveWidgetName(FieldMeta<dynamic> field) {
    if (field.widget != null && field.widget!.trim().isNotEmpty) {
      return _normalizeWidgetName(field.widget!);
    }

    return _defaultWidgetForType(field.type);
  }

  String _normalizeWidgetName(String value) {
    final normalized = value
        .trim()
        .replaceAll('-', '')
        .replaceAll('_', '')
        .toLowerCase();

    switch (normalized) {
      case 'jsonfile':
        return 'jsonFile';

      case 'multiselect':
        return 'multiselect';

      case 'daterange':
        return 'dateRange';

      default:
        return normalized;
    }
  }

  String _defaultWidgetForType(EntityFieldType type) {
    switch (type) {
      case EntityFieldType.text:
        return 'text';

      case EntityFieldType.email:
        return 'email';

      case EntityFieldType.password:
        return 'password';

      case EntityFieldType.phone:
        return 'text';

      case EntityFieldType.textarea:
        return 'textarea';

      case EntityFieldType.number:
        return 'number';

      case EntityFieldType.currency:
        return 'currency';

      case EntityFieldType.boolean:
        return 'switch';

      case EntityFieldType.select:
        return 'select';

      case EntityFieldType.multiselect:
        return 'multiselect';

      case EntityFieldType.date:
        return 'date';

      case EntityFieldType.time:
        return 'time';

      case EntityFieldType.dateRange:
        return 'dateRange';

      case EntityFieldType.slider:
        return 'slider';

      case EntityFieldType.reference:
        return 'reference';

      case EntityFieldType.jsonFile:
        return 'jsonFile';

      case EntityFieldType.group:
      case EntityFieldType.array:
      case EntityFieldType.custom:
        return 'unsupported';
    }
  }

  Map<String, EntityFieldWidgetBuilder> _defaultBuilders() {
    return {
      'text': _textBuilder,
      'email': _textBuilder,
      'password': _textBuilder,
      'phone': _textBuilder,
      'textarea': _textBuilder,

      'number': _numberBuilder,
      'currency': _numberBuilder,

      'switch': _booleanBuilder,
      'checkbox': _booleanBuilder,

      'select': _selectBuilder,
      'reference': _referenceBuilder,
      'multiselect': _multiselectBuilder,

      'jsonFile': _jsonFileBuilder,
    };
  }

  static Widget _textBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return InputTextField(field: field);
  }

  static Widget _numberBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return AppNumberField(field: field);
  }

  static Widget _booleanBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return AppBooleanField(field: field);
  }

  static Widget _selectBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return AppSelectField(field: field);
  }

  static Widget _multiselectBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return AppMultiSelectField(field: field);
  }

  static Widget _jsonFileBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    return ReactiveJsonFileField(
      formControlName: field.name,
      label: field.label,
      hint: field.placeholder,
      //required: field.required,
    );
  }

  Widget _referenceBuilder({
    required BuildContext context,
    required FieldMeta<dynamic> field,
    required FormGroup form,
    required AbstractControl<dynamic> control,
    required EntityMode mode,
  }) {
    final reference = field.reference;

    if (reference == null) {
      return Text('Reference configuration is missing for ${field.name}.');
    }

    return ReactiveFormField<dynamic, dynamic>(
      formControlName: field.name,
      builder: (state) => ReactiveFieldLayout(
        field: field,
        control: state.control,
        child: ReferenceField(
          schema: _referenceSchema(field),
          repository: _referenceRepository,
          form: form,
          value: state.value,
          enabled: state.control.enabled,
          showLabel: false,
          onChanged: state.didChange,
        ),
      ),
    );
  }

  Map<String, dynamic> _referenceSchema(FieldMeta<dynamic> field) {
    final reference = field.reference!;
    final lookup = reference.lookup;

    return {
      'name': field.name,
      'label': field.label,
      'type': 'reference',
      'validationRules': field.validationRules,
      'reference': {
        if (reference.table != null) 'table': reference.table,
        if (reference.column != null) 'column': reference.column,
        'lookup': {
          'strategy': lookup.strategy,
          'endpoint': lookup.endpoint,
          'displayField': lookup.displayField,
          'valueField': lookup.valueField,
          'loadMode': lookup.loadMode,
          'preload': lookup.preload,
          'cache': lookup.cache,
          'cacheDurationSeconds': lookup.cacheDurationSeconds,
          'search': {
            'enabled': lookup.search.enabled,
            'queryParameter': lookup.search.queryParameter,
            'minCharacters': lookup.search.minCharacters,
            'pageSize': lookup.search.pageSize,
          },
          'ui': {
            'widget': lookup.ui.widget,
            'placeholder': lookup.ui.placeholder,
            'loadingText': lookup.ui.loadingText,
            'emptyText': lookup.ui.emptyText,
            'allowClear': lookup.ui.allowClear,
            'showDescription': lookup.ui.showDescription,
          },
          'queryParameters': lookup.queryParameters,
          'dependsOn': lookup.dependsOn,
          'filterParameters': lookup.filterParameters,
          if (lookup.detailEndpoint != null)
            'detailEndpoint': lookup.detailEndpoint,
        },
      },
    };
  }

  LookupRepository _createDefaultLookupRepository() {
    final api = RestApi(baseUrl: ProfileConstants.api.toString());

    return LookupRepository(
      fetcher: (endpoint, {query}) async {
        final response = await api.requestWithResponse<dynamic>(
          endpointPath: endpoint,
          method: 'GET',
          queryParams: query,
        );

        final responseData = _unwrapLookupResponse(response.data);

        return ApiParser.parseList<Map<String, dynamic>>(
          responseData,
          (json) => Map<String, dynamic>.from(json),
        );
      },
    );
  }

  dynamic _unwrapLookupResponse(dynamic response) {
    if (response is! Map) return response;

    final map = Map<String, dynamic>.from(response);
    final status = map['status'];

    if (status == false ||
        (status is String &&
            const {
              'false',
              'error',
              'failed',
            }.contains(status.toLowerCase()))) {
      throw StateError(
        map['message']?.toString() ??
            map['error']?.toString() ??
            'Reference lookup failed.',
      );
    }

    if (map.containsKey('body')) return map['body'];
    if (map.containsKey('data')) return map['data'];

    return response;
  }
}

class _UnsupportedFieldWidget extends StatelessWidget {
  const _UnsupportedFieldWidget({
    required this.field,
    required this.widgetName,
  });

  final FieldMeta<dynamic> field;
  final String widgetName;

  @override
  Widget build(BuildContext context) {
    return Text('Unsupported field widget: $widgetName (${field.name})');
  }
}
