import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/widgets/list/entity_compact_list.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_header.dart';

void main() {
  testWidgets('shows a search toolbar and list without a grid toggle', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 600,
            child: EntityCompactList<String>(
              items: const ['Alpha', 'Beta'],
              titleBuilder: (item) => item,
              customItemBuilder: (context, item) => ListTile(title: Text(item)),
              showStatusFilter: false,
              showPagination: false,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.byType(EntityListHeader), findsNothing);
    expect(find.byIcon(Icons.grid_view_rounded), findsNothing);
    expect(find.byIcon(Icons.view_list_rounded), findsNothing);
  });
}
