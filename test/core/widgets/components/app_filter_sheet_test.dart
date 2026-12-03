import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/widgets/components/app_filter_sheet.dart';

void main() {
  testWidgets('split layout preserves its parent background', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const shellBackground = Color(0xFF123456);
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 1024,
              height: 600,
              child: ColoredBox(
                color: shellBackground,
                child: AppFilterSheet(
                  open: false,
                  onClose: () {},
                  presentation: AppFilterPresentation.split,
                  mainContent: const SizedBox.expand(),
                  child: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == shellBackground,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox &&
            widget.color == theme.colorScheme.surfaceContainer,
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Material &&
            widget.color == theme.colorScheme.surfaceContainer,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! DecoratedBox) return false;
        final decoration = widget.decoration;
        if (decoration is! BoxDecoration) return false;
        final border = decoration.border;
        return border is Border &&
            border.right.color == theme.colorScheme.outlineVariant;
      }),
      findsOneWidget,
    );
  });
}
