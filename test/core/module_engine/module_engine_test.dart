import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_sass_app/core/api/rest_api.dart';
import 'package:ud_sass_app/core/config/app_logger.dart';
import 'package:ud_sass_app/core/config/local_storage.dart';
import 'package:ud_sass_app/core/module_engine/models/module_metadata.dart';
import 'package:ud_sass_app/core/module_engine/repository/module_metadata_repository.dart';
import 'package:ud_sass_app/core/module_engine/repository/module_record_repository.dart';
import 'package:ud_sass_app/core/module_engine/utils/metadata_presentation_mapper.dart';
import 'package:ud_sass_app/metadata_designer/models/metadata_module.dart';
import 'package:ud_sass_app/metadata_designer/models/metadata_module_version.dart';
import 'package:ud_sass_app/metadata_designer/models/metadata_schema.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('module metadata is cached by tenant and module ID', () async {
    final cache = ModuleMetadataCache();
    var loads = 0;

    final first = await cache.getOrLoad(
      tenantId: 'tenant-a',
      moduleId: 'account-module',
      loader: () async {
        loads++;
        return _module();
      },
    );
    final second = await cache.getOrLoad(
      tenantId: 'tenant-a',
      moduleId: 'account-module',
      loader: () async {
        loads++;
        return _module();
      },
    );

    expect(second, same(first));
    expect(loads, 1);
    expect(
      cache.read(tenantId: 'tenant-a', moduleId: 'account-module'),
      same(first),
    );
    expect(
      cache.read(tenantId: 'tenant-b', moduleId: 'account-module'),
      isNull,
    );
  });

  test('record IDs follow the configured detail endpoint placeholder', () {
    final metadata = ModuleMetadata.fromModule(tenantId: '', module: _module());

    expect(
      metadata.idForRecord({'tax_id': 'TAX-1', 'account_id': 'ACC-1'}),
      'ACC-1',
    );
  });

  test(
    'form models honor visibility, read-only modes, and validation rules',
    () {
      final metadata = ModuleMetadata.fromModule(
        tenantId: '',
        module: _module(),
      );
      final createFields =
          MetadataPresentationMapper.form(metadata).json['fields'] as List;
      final editFields =
          MetadataPresentationMapper.form(metadata, edit: true).json['fields']
              as List;
      final createNames = createFields
          .map((field) => (field as Map)['name'])
          .toSet();
      final editByName = {
        for (final field in editFields) (field as Map)['name']: field,
      };

      expect(createNames, contains('account_number'));
      expect(createNames, isNot(contains('account_id')));
      expect(
        (createFields.firstWhere((field) => field['name'] == 'account_number')
            as Map)['validations']['maxLength'],
        20,
      );
      expect(editByName['locked_field']!['readOnly'], isTrue);
    },
  );

  test(
    'update uses the schema method and substitutes endpoint placeholders',
    () async {
      AppLogger.configure(isProduction: false);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      SharedPreferencesStrategy().setPreferencesInstance(preferences);
      AppLocalStorage().setStorage(StorageType.sharedPreferences);
      final adapter = _CapturingAdapter();
      final api = RestApi(
        baseUrl: 'https://api.example.test',
        dio: Dio()..httpClientAdapter = adapter,
      );
      final repository = RestModuleRecordRepository(api: api);

      await repository.update(
        metadata: ModuleMetadata.fromModule(tenantId: '', module: _module()),
        id: 'ACC-1',
        data: const {'legal_name': 'Updated account'},
      );

      expect(adapter.request?.method, 'PUT');
      expect(adapter.request?.uri.path, '/account/ACC-1');
    },
  );
}

MetaModule _module() {
  return MetaModule(
    moduleId: 'account-module',
    moduleCode: 'account',
    moduleName: 'Account',
    apiBasePath: '/crm',
    schemaName: 'crm',
    tableName: 'crm_account',
    currentVersion: 1,
    isActive: true,
    metaModuleVersions: [
      MetaModuleVersion(
        moduleId: 'account-module',
        versionNo: 1,
        publicationStatus: 'published',
        schemaJson: MetadataSchema.fromJson({
          'entity': 'account',
          'title': 'Account',
          'primaryKey': 'tax_id',
          'api': [
            {
              'operation': 'list',
              'path': '/account',
              'method': 'GET',
              'enabled': true,
            },
            {
              'operation': 'detail',
              'path': '/account/{account_id}',
              'method': 'GET',
              'enabled': true,
            },
            {
              'operation': 'update',
              'path': '/account/{account_id}',
              'method': 'PUT',
              'enabled': true,
            },
          ],
          'fields': [
            {
              'name': 'account_id',
              'label': 'Account ID',
              'type': 'uuid',
              'visibility': {
                'show': ['table', 'detail'],
              },
            },
            {
              'name': 'account_number',
              'label': 'Account Number',
              'type': 'string',
              'visibility': {
                'show': ['create', 'edit'],
                'required': ['edit'],
              },
              'validationRules': [
                {'type': 'maxLength', 'value': 20},
              ],
            },
            {
              'name': 'locked_field',
              'label': 'Locked',
              'type': 'string',
              'visibility': {
                'show': ['create', 'edit'],
                'readOnly': ['edit'],
              },
            },
          ],
        }),
      ),
    ],
  );
}

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}
