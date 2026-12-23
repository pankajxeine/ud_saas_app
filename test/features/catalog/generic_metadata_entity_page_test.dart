import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/widgets/list/entity_model.dart';
import 'package:ud_sass_app/core/widgets/list/entity_selection_sheet.dart';
import 'package:ud_sass_app/core/widgets/list/entity_view_page.dart';
import 'package:ud_sass_app/core/widgets/list/entity_view_page.dart';

void main() {
  testWidgets('desktop item selection opens the shared selection sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: EntityViewPage<String>(
          title: 'Modules',
          items: const ['Module A', 'Module B'],
          formMeta: entityMetaFromJson({
            'entityName': 'Module',
            'fields': <Map<String, dynamic>>[],
          }),
          keyBuilder: (item) => item,
          titleBuilder: (item) => item,
          formDataBuilder: (_) => const {},
          onSave: (_, _) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose Module'), findsOneWidget);
    await tester.tap(find.text('Choose Module'));
    await tester.pumpAndSettle();

    expect(find.byType(EntitySelectionSheet<String>), findsOneWidget);
    expect(find.text('Select Module'), findsOneWidget);
    expect(find.text('Module B'), findsOneWidget);
  });
}
