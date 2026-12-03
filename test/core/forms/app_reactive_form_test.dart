import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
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
