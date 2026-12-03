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
