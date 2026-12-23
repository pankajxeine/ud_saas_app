import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/forms/models/field_meta.dart';
import 'package:ud_sass_app/core/widgets/components/search_empty_state.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_page.dart';

void main() {
  testWidgets('uses a custom error state when loading fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntityListPage<String>(
            title: 'Modules',
            items: const [],
            titleBuilder: (item) => item,
            error: 'Request failed',
            errorWidget: const Text('Unable to load metadata modules'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load metadata modules'), findsOneWidget);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('shows a searchable empty state with a working clear action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntityListPage<String>(
            title: 'Modules',
            items: const ['Module A'],
            titleBuilder: (item) => item,
            customItemBuilder: (context, item) => ListTile(title: Text(item)),
            showGrid: false,
            showFilters: false,
            searchEmptyBuilder: (context, query, onClear) => SearchEmptyState(
              query: query,
              entityName: 'metadata modules',
              onClear: onClear,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(SearchBar), 'missing');
    await tester.pumpAndSettle();

    expect(
      find.text('No metadata modules found for "missing".'),
      findsOneWidget,
    );
    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Module A'), findsOneWidget);
  });

  testWidgets('create action opens and submits a form in the shared sheet', (
    tester,
  ) async {
    const formMeta = EntityMeta(
      entityName: 'Module',
      fields: [
        FieldMeta<String>(
          name: 'name',
          label: 'Name',
          type: EntityFieldType.text,
        ),
      ],
    );
    Map<String, dynamic>? submitted;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntityListPage<String>(
            title: 'Modules',
            items: const ['Existing module'],
            titleBuilder: (item) => item,
            formMeta: formMeta,
            onCreateSubmit: (data) async {
              submitted = data;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create'), findsOneWidget);
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Create'), findsNothing);
    expect(find.text('Create Modules'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'New module');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submitted?['name'], 'New module');
    expect(find.text('Create'), findsOneWidget);
  });

  testWidgets('edit action loads selected data into the shared sheet', (
    tester,
  ) async {
    const formMeta = EntityMeta(
      entityName: 'Module',
      fields: [
        FieldMeta<String>(
          name: 'name',
          label: 'Name',
          type: EntityFieldType.text,
        ),
      ],
    );
    String? submittedItem;
    Map<String, dynamic>? submitted;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntityListPage<String>(
            title: 'Modules',
            items: const ['Existing module'],
            titleBuilder: (item) => item,
            formMeta: formMeta,
            formDataBuilder: (item) => {'name': item},
            onEditSubmit: (item, data) async {
              submittedItem = item;
              submitted = data;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Modules'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).initialValue,
      'Existing module',
    );

    await tester.enterText(find.byType(TextFormField), 'Updated module');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submittedItem, 'Existing module');
    expect(submitted?['name'], 'Updated module');
  });
}
