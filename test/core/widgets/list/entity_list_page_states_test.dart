import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
