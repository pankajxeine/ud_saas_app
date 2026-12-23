import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_content.dart';

void main() {
  testWidgets('supports a shrink-wrapped list inside a scroll view', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntityListContent<String>(
              items: const ['Version 1', 'Version 2'],
              itemBuilder: (context, item, _) => ListTile(title: Text(item)),
              isGridView: false,
              showGrid: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Version 1'), findsOneWidget);
    expect(find.text('Version 2'), findsOneWidget);
  });
}
