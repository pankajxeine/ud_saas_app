import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/forms/models/field_meta.dart';
import 'package:ud_sass_app/features/catalog/pages/modules/generic_metadata_entity_page.dart';

void main() {
  testWidgets('mobile selected item details can switch from a sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const items = [
      _TestEntity(id: 'alpha', name: 'Alpha'),
      _TestEntity(id: 'beta', name: 'Beta'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GenericMetadataEntityPage<_TestEntity>(
            title: 'Modules',
            items: items,
            selectedKey: 'alpha',
            formMeta: const EntityMeta(
              entityName: 'Module',
              fields: [
                FieldMeta<String>(
                  name: 'name',
                  label: 'Name',
                  type: EntityFieldType.text,
                ),
              ],
            ),
            keyBuilder: (item) => item.id,
            titleBuilder: (item) => item.name,
            formDataBuilder: (item) => {'name': item.name},
            onSave: (_, _) async {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('Back to Modules'), findsNothing);
    final titlePicker = find.byTooltip('Select another Module');
    expect(titlePicker, findsOneWidget);

    await tester.tap(titlePicker);
    await tester.pumpAndSettle();

    expect(find.text('Select Module'), findsOneWidget);
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();

    expect(find.text('Beta'), findsWidgets);
  });

  testWidgets('tablet details title opens the item selection sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GenericMetadataEntityPage<_TestEntity>(
            title: 'Modules',
            items: const [
              _TestEntity(id: 'alpha', name: 'Alpha'),
              _TestEntity(id: 'beta', name: 'Beta'),
            ],
            selectedKey: 'alpha',
            formMeta: const EntityMeta(
              entityName: 'Module',
              fields: [
                FieldMeta<String>(
                  name: 'name',
                  label: 'Name',
                  type: EntityFieldType.text,
                ),
              ],
            ),
            keyBuilder: (item) => item.id,
            titleBuilder: (item) => item.name,
            formDataBuilder: (item) => {'name': item.name},
            onSave: (_, _) async {},
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Select another Module'));
    await tester.pumpAndSettle();

    expect(find.text('Select Module'), findsOneWidget);
  });
}

class _TestEntity {
  const _TestEntity({required this.id, required this.name});

  final String id;
  final String name;
}
