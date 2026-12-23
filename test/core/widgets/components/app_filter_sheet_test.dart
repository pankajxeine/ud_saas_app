import 'package:material_ui/material_ui.dart';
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
    final panelCard = tester.widget<Card>(find.byType(Card));
    expect(panelCard.color, Colors.transparent);
    final panelShape = panelCard.shape! as RoundedRectangleBorder;
    expect(
      panelShape.side.color,
      theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
    );
  });
}
