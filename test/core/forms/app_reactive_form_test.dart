import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/forms/models/field_meta.dart';

void main() {
  const formMeta = EntityMeta(
    entityName: 'Example',
    fields: [
      FieldMeta<String>(
        name: 'name',
        label: 'Name',
        type: EntityFieldType.text,
      ),
    ],
  );

  testWidgets('form cards show their border by default', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _themeWithCardBorder(),
        home: const Scaffold(body: AppReactiveForm(meta: formMeta)),
      ),
    );

    final material = _formCardMaterial(tester);
    expect(
      material.shape,
      isA<RoundedRectangleBorder>().having(
        (shape) => shape.side.style,
        'border style',
        BorderStyle.solid,
      ),
    );
  });

  testWidgets('showBorder false removes the form card border', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _themeWithCardBorder(),
        home: const Scaffold(
          body: AppReactiveForm(meta: formMeta, showBorder: false),
        ),
      ),
    );

    final material = _formCardMaterial(tester);
    expect(
      material.shape,
      isA<RoundedRectangleBorder>().having(
        (shape) => shape.side.style,
        'border style',
        BorderStyle.none,
      ),
    );
  });

  testWidgets('save action is compact and shows loading then API success', (
    tester,
  ) async {
    final resultCompleter = Completer<AppFormSubmitResult>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: formMeta,
            onSubmitResult: (_) => resultCompleter.future,
          ),
        ),
      ),
    );

    final saveButton = find.byType(FilledButton);
    expect(tester.getSize(saveButton).width, lessThan(400));

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Saving'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    resultCompleter.complete(
      const AppFormSubmitResult.success('Saved by the API'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved by the API'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('form shows API failure message in the action footer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: formMeta,
            onSubmitResult: (_) async =>
                const AppFormSubmitResult.failure('The API rejected this save'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('The API rejected this save'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('array fields render and can add an item when omitted', (
    tester,
  ) async {
    final navigationMeta = entityMetaFromJson({
      'entityName': 'Navigation',
      'fields': [
        {
          'name': 'surfaces',
          'label': 'Surfaces',
          'type': 'array',
          'itemMeta': {
            'name': 'surface',
            'label': 'Surface',
            'type': 'group',
            'fields': [
              {'name': 'surface_code', 'label': 'Surface code', 'type': 'text'},
            ],
          },
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: navigationMeta,
            mode: EntityMode.edit,
            initialData: const {},
          ),
        ),
      ),
    );

    expect(find.text('Surfaces'), findsOneWidget);
    expect(find.text('Add Surfaces'), findsOneWidget);

    await tester.tap(find.text('Add Surfaces'));
    await tester.pump();

    expect(find.text('Surfaces 1'), findsOneWidget);
    expect(find.text('Surface code'), findsOneWidget);
  });

  testWidgets('number field binds numeric control and submits a number', (
    tester,
  ) async {
    final numberMeta = entityMetaFromJson({
      'entityName': 'Category',
      'fields': [
        {'name': 'sort_order', 'label': 'Sort order', 'type': 'number'},
      ],
    });
    Map<String, dynamic>? submitted;

    expect(numberMeta.fields.single.widget, 'number');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppReactiveForm(
            meta: numberMeta,
            initialData: const {'sort_order': 7},
            onSubmit: (data) async {
              submitted = data;
            },
          ),
        ),
      ),
    );

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '7',
    );

    await tester.enterText(find.byType(TextField), '12');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(submitted?['sort_order'], isA<num>());
    expect(submitted?['sort_order'], 12);
  });
}

ThemeData _themeWithCardBorder() => ThemeData(
  cardTheme: CardThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Colors.red),
    ),
  ),
);

Material _formCardMaterial(WidgetTester tester) {
  final card = find.byType(Card).first;
  return tester.widget<Material>(
    find.descendant(of: card, matching: find.byType(Material)).first,
  );
}
