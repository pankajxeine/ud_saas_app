import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/layouts/widgets/app_bar.dart';
import 'package:ud_sass_app/core/layouts/widgets/app_sidebar.dart';
import 'package:ud_sass_app/core/navigation/app_route_definition.dart';
import 'package:ud_sass_app/core/navigation/app_route_registry.dart';
import 'package:ud_sass_app/features/catalog/catalog_routes.dart';

void main() {
  test('catalog detail breadcrumbs include their parent page', () {
    final breadcrumbs = AppRouteRegistry.breadcrumbs(
      CatalogRoutes.staticRoutes,
      '/catalog-modules/example',
    );

    expect(breadcrumbs.map((route) => route.label).toList(), [
      'Modules',
      'Catalog Details',
    ]);
  });

  testWidgets('shows expand toggle before back and displays breadcrumbs', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 380,
              height: 68,
              child: AppTopBar(
                isMobile: false,
                collapsed: true,
                onToggle: () {},
                onBack: () {},
                breadcrumbs: const ['Workspace', 'Modules'],
                showNotifications: false,
                showProfile: false,
              ),
            ),
          ),
        ),
      ),
    );

    final toggle = find.byTooltip('Expand navigation');
    final back = find.byTooltip('Back');
    expect(toggle, findsOneWidget);
    expect(back, findsOneWidget);
    expect(tester.getCenter(toggle).dx, lessThan(tester.getCenter(back).dx));
    expect(find.text('Workspace'), findsOneWidget);
    expect(find.text('Modules'), findsOneWidget);
  });

  testWidgets('uses the active theme primary for the selected route', (
    tester,
  ) async {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.deepOrange);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: scheme),
        home: Scaffold(
          body: AppSidebar(
            collapsed: true,
            currentRoute: '/home',
            routesList: [
              AppRouteDefinition(
                name: 'home',
                path: '/home',
                label: 'Home',
                showInSidebar: true,
                builder: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == scheme.primary,
      ),
      findsOneWidget,
    );
  });

  testWidgets('avoids overflow while the sidebar expands', (tester) async {
    tester.view.physicalSize = const Size(640, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var collapsed = true;

    Widget buildApp() {
      return MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              AppSidebar(
                collapsed: collapsed,
                currentRoute: '/home',
                routesList: [
                  AppRouteDefinition(
                    name: 'home',
                    path: '/home',
                    label: 'Home',
                    showInSidebar: true,
                    builder: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp());
    collapsed = false;
    await tester.pumpWidget(buildApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
