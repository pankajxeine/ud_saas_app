import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_sass_app/core/layouts/app_layout.dart';
import 'package:ud_sass_app/core/layouts/widgets/app_bar.dart';
import 'package:ud_sass_app/core/navigation/app_route_definition.dart';
import 'package:ud_sass_app/core/theme/bloc/theme_cubit.dart';
import 'package:ud_sass_app/core/theme/theme_utils.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('shows mobile breadcrumbs and back in the page content', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final preferences = await SharedPreferences.getInstance();
    final settings = await loadSettings(preferences);
    final themeCubit = ThemeCubit(
      initialSettings: settings,
      preferences: preferences,
    );
    addTearDown(themeCubit.close);

    const routes = [
      AppRouteDefinition(
        name: 'parent',
        path: '/parent',
        label: 'Parent',
        builder: _buildParent,
      ),
      AppRouteDefinition(
        name: 'child',
        path: '/child',
        label: 'Child',
        parentName: 'parent',
        builder: _buildChild,
      ),
    ];
    final router = GoRouter(
      initialLocation: '/child',
      routes: [
        ShellRoute(
          builder: (context, state, child) =>
              AppLayout(body: child, routesList: routes),
          routes: [
            GoRoute(path: '/parent', builder: _buildParent),
            GoRoute(path: '/child', builder: _buildChild),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider.value(
        value: themeCubit,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final appBar = find.byType(AppTopBar);
    expect(
      find.descendant(of: appBar, matching: find.text('Child')),
      findsNothing,
    );
    expect(
      find.descendant(of: appBar, matching: find.byTooltip('Back')),
      findsNothing,
    );
    expect(find.text('Parent'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/parent');
    expect(find.byTooltip('Back'), findsNothing);
  });
}

Widget _buildParent(BuildContext context, GoRouterState state) =>
    const Center(child: Text('Parent page'));

Widget _buildChild(BuildContext context, GoRouterState state) =>
    const Center(child: Text('Child page'));
