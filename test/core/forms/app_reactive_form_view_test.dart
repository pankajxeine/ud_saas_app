import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';

void main() {
  testWidgets('view mode displays metadata instead of disabled inputs', (
    tester,
  ) async {
    final meta = entityMetaFromJson({
      'entityName': 'Record',
      'fields': [
        {
          'name': 'identifier',
          'title': 'Identifier',
          'type': 'text',
          'editable': false,
          'placeholder': 'Generated automatically',
          'helpText': 'System reference',
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AppReactiveForm(
              meta: meta,
              mode: EntityMode.view,
              initialData: const {'identifier': 'REC-42'},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Identifier'), findsOneWidget);
    expect(find.text('REC-42'), findsOneWidget);
    expect(find.text('Generated automatically'), findsNothing);
    expect(find.text('System reference'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
  });
}
