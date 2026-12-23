import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/forms/models/field_meta.dart';
import 'package:ud_sass_app/core/forms/registry/entity_field_widget_registry.dart';
import 'package:ud_sass_app/core/lookup/lookup_respository.dart';

const _referenceSchema = <String, dynamic>{
  'entityName': 'Invoice',
  'fields': [
    {'name': 'company_id', 'label': 'Company ID', 'type': 'text'},
    {
      'name': 'account_id',
      'label': 'Account',
      'type': 'reference',
      'validationRules': {'required': true},
      'reference': {
        'table': 'crm_account',
        'column': 'account_id',
        'responseField': 'account',
        'lookup': {
          'strategy': 'remote',
          'endpoint': '/crm_account',
          'displayField': 'name',
          'valueField': 'account_id',
          'loadMode': 'search',
          'cache': true,
          'search': {
            'enabled': true,
            'queryParameter': 'search',
            'minCharacters': 2,
            'pageSize': 20,
          },
          'dependsOn': ['company_id'],
          'filterParameters': {'company_id': 'company_id'},
        },
      },
    },
  ],
};

void main() {
  test('reference metadata preserves search and dependency configuration', () {
    final metadata = entityMetaFromJson(_referenceSchema);
    final reference = metadata.fields.last.reference!;

    expect(metadata.fields.last.type, EntityFieldType.reference);
    expect(reference.table, 'crm_account');
    expect(reference.column, 'account_id');
    expect(reference.responseField, 'account');
    expect(reference.lookup.loadMode, 'search');
    expect(reference.lookup.search.minCharacters, 2);
    expect(reference.lookup.search.pageSize, 20);
    expect(reference.lookup.dependsOn, ['company_id']);
    expect(reference.lookup.filterParameters, {'company_id': 'company_id'});
  });

  testWidgets('registry renders reference and submits selected remote value', (
    tester,
  ) async {
    final requests = <({String endpoint, Map<String, dynamic>? query})>[];
    Map<String, dynamic>? submitted;
    final lookupRepository = LookupRepository(
      fetcher: (endpoint, {query}) async {
        requests.add((endpoint: endpoint, query: query));
        return [
          {'account_id': 42, 'name': 'Acme Account'},
        ];
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AppReactiveForm(
              meta: entityMetaFromJson(_referenceSchema),
              initialData: const {'company_id': 'company-7'},
              registry: EntityFieldWidgetRegistry(
                lookupRepository: lookupRepository,
              ),
              onSubmitResult: (data) async {
                submitted = data;
                return const AppFormSubmitResult.success('Saved');
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Account'), findsOneWidget);
    expect(requests, isEmpty);

    await tester.enterText(find.byType(TextFormField).last, 'Ac');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.endpoint, '/crm_account');
    expect(requests.single.query, {
      'company_id': 'company-7',
      'search': 'Ac',
      'pageSize': 20,
    });
    expect(find.text('Acme Account'), findsOneWidget);

    await tester.tap(find.text('Acme Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submitted?['account_id'], 42);
  });

  testWidgets('view mode displays related reference fields from response', (
    tester,
  ) async {
    final metadata = entityMetaFromJson({
      'entityName': 'Catalog module',
      'fields': [
        {
          'name': 'application_id',
          'label': 'Application',
          'type': 'reference',
          'reference': {
            'responseField': 'application',
            'lookup': {
              'endpoint': '/application',
              'displayField': 'name',
              'valueField': 'application_id',
            },
          },
        },
        {
          'name': 'category_id',
          'label': 'Category',
          'type': 'reference',
          'reference': {
            'responseField': 'category',
            'lookup': {
              'endpoint': '/module_category',
              'displayField': 'name',
              'valueField': 'category_id',
            },
          },
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: metadata,
            mode: EntityMode.view,
            initialData: const {
              'application_id': '43f175b0-8f09-4f90-8f99-963f97357f79',
              'category_id': '88018f15-08ce-4d04-a5e4-fc7c6cc843d0',
              'application': {
                'application_id': '43f175b0-8f09-4f90-8f99-963f97357f79',
                'name': 'cpanel',
              },
              'category': {
                'category_id': '88018f15-08ce-4d04-a5e4-fc7c6cc843d0',
                'name': 'Database',
              },
            },
          ),
        ),
      ),
    );

    expect(find.text('cpanel'), findsOneWidget);
    expect(find.text('Database'), findsOneWidget);
    expect(find.text('43f175b0-8f09-4f90-8f99-963f97357f79'), findsNothing);
    expect(find.text('88018f15-08ce-4d04-a5e4-fc7c6cc843d0'), findsNothing);
  });

  testWidgets('view mode matches an array relation by reference ID', (
    tester,
  ) async {
    final metadata = entityMetaFromJson({
      'entityName': 'Invoice',
      'fields': [
        {
          'name': 'account_id',
          'label': 'Account',
          'type': 'reference',
          'reference': {
            'responseField': 'accounts',
            'lookup': {
              'endpoint': '/crm_account',
              'displayField': 'name',
              'valueField': 'account_id',
            },
          },
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: metadata,
            mode: EntityMode.view,
            initialData: const {
              'account_id': 'account-2',
              'accounts': [
                {'account_id': 'account-1', 'name': 'Other Account'},
                {'account_id': 'account-2', 'name': 'Selected Account'},
              ],
            },
          ),
        ),
      ),
    );

    expect(find.text('Selected Account'), findsOneWidget);
    expect(find.text('Other Account'), findsNothing);
  });
}
