import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';

const _formSchema = <String, dynamic>{
  'entityName': 'Application',
  'fields': [
    {'name': 'name', 'label': 'Name', 'type': 'text'},
  ],
};

void main() {
  testWidgets('PageHeader opens schema form and submits API result', (
    tester,
  ) async {
    Map<String, dynamic>? submittedData;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PageHeader(
              title: 'Application',
              formSchema: _formSchema,
              initialData: const {'name': 'Current name'},
              onSubmit: (data) async {
                submittedData = data;
                return const AppFormSubmitResult.success('Updated by API');
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Save'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submittedData, {'name': 'Current name'});
    expect(find.text('Updated by API'), findsOneWidget);
  });

  testWidgets('PageHeader cancel closes the edit form and calls parent', (
    tester,
  ) async {
    var cancelled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PageHeader(
              title: 'Application',
              formSchema: _formSchema,
              onSubmit: (_) async =>
                  const AppFormSubmitResult.success('Updated'),
              onCancel: () => cancelled = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(cancelled, isTrue);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Edit'), findsOneWidget);
  });
}
