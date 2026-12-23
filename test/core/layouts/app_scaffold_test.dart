import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/layouts/app_scaffold.dart';
import 'package:ud_sass_app/core/layouts/layout/layout_scope.dart';
import 'package:ud_sass_app/core/layouts/widgets/app_bar.dart';

void main() {
  testWidgets('mobile app bar opens the scaffold drawer', (tester) async {
    final scaffoldKey = GlobalKey<ScaffoldState>();

    await tester.pumpWidget(
      MaterialApp(
        home: AppScaffold(
          scaffoldKey: scaffoldKey,
          drawer: const Drawer(child: Text('Navigation menu')),
          body: MainLayoutScope(
            breakpoint: LayoutBreakpoint.mobile,
            openDrawer: () => scaffoldKey.currentState?.openDrawer(),
            child: const Column(
              children: [
                SizedBox(
                  height: 68,
                  child: AppTopBar(
                    isMobile: true,
                    showNotifications: false,
                    showProfile: false,
                  ),
                ),
                Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();

    expect(find.text('Navigation menu'), findsOneWidget);
  });
}
