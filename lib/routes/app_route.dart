import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_state.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_bloc.dart';

import '../core/navigation/app_router.dart';
import '../core/navigation/app_route_definition.dart';
import '../core/navigation/app_route_registry.dart';
import '../core/navigation/go_router_refresh_stream.dart';

import '../../core/utils/security_utils.dart';
import 'route_repository.dart';
import 'app_navigation_config.dart';

class AppRoute {
  AppRoute._();

  static GoRouter? _router;
  static GoRouterRefreshStream? _authRefresh;

  static GoRouter get router {
    final currentRouter = _router;

    if (currentRouter == null) {
      throw StateError(
        'AppRoute is not initialized. '
        'Call AppRoute.initialize() before accessing AppRoute.router.',
      );
    }

    return currentRouter;
  }

  static bool get isInitialized => _router != null;

  static Future<GoRouter> initialize({
    required AuthBloc authBloc,
    RouteRepository? routeRepository,
    String initialLocation = '/dashboard',
    String loginPath = '/login',
    String homePath = '/dashboard',
    String callbackPath = '/auth/callback',
    GlobalKey<NavigatorState>? navigatorKey,
    List<NavigatorObserver> observers = const [],
  }) async {
    AppNavigationConfig.registerPageBuilders();

    final List<Map<String, dynamic>> dynamicJson;

    if (routeRepository != null) {
      dynamicJson = await routeRepository.getRoutes();
    } else {
      dynamicJson = const [];
    }

    debugPrint('****dynamicJson**** : $dynamicJson');

    final List<AppRouteDefinition> routes = AppNavigationConfig.buildRoutes(
      dynamicJson: dynamicJson,
    );

    AppRouteRegistry.validate(routes);

    _validateConfiguration(
      routes: routes,
      loginPath: loginPath,
      homePath: homePath,
      callbackPath: callbackPath,
      initialLocation: initialLocation,
    );

    final newAuthRefresh = GoRouterRefreshStream(authBloc.stream);

    GoRouter? newRouter;

    try {
      print("create new route ${authBloc.state.status}");
      newRouter = AppRouter.create(
        routes: routes,
        initialLocation: initialLocation,
        loginPath: loginPath,
        homePath: homePath,
        callbackPath: callbackPath,
        navigatorKey: navigatorKey,
        observers: observers,
        refreshListenable: newAuthRefresh,

        // Use AuthBloc state as the source of truth.
        isLoggedIn: () => authBloc.state.status == AuthStatus.authenticated,
      );

      final oldRouter = _router;
      final oldAuthRefresh = _authRefresh;

      _router = newRouter;
      _authRefresh = newAuthRefresh;

      oldRouter?.dispose();
      oldAuthRefresh?.dispose();

      return newRouter;
    } catch (_) {
      newRouter?.dispose();
      newAuthRefresh.dispose();
      rethrow;
    }
  }

  static void _validateConfiguration({
    required List<AppRouteDefinition> routes,
    required String loginPath,
    required String homePath,
    required String callbackPath,
    required String initialLocation,
  }) {
    final enabledRoutes = routes.where((route) => route.enabled).toList();

    final loginRoutes = enabledRoutes
        .where((route) => route.path == loginPath)
        .toList();

    if (loginRoutes.isEmpty) {
      throw StateError('Login route "$loginPath" is missing or disabled.');
    }

    if (loginRoutes.any((route) => route.requiresAuth)) {
      throw StateError(
        'Login route "$loginPath" must have requiresAuth: false.',
      );
    }

    // OAuth callback must exist and be publicly accessible.
    final callbackRoutes = enabledRoutes
        .where((route) => route.path == callbackPath)
        .toList();

    if (callbackRoutes.isEmpty) {
      throw StateError(
        'OAuth callback route "$callbackPath" is missing or disabled.',
      );
    }

    if (callbackRoutes.any((route) => route.requiresAuth)) {
      throw StateError(
        'OAuth callback route "$callbackPath" must have requiresAuth: false.',
      );
    }

    final homeUri = Uri.parse(homePath);

    final hasHomeRoute = enabledRoutes.any(
      (route) => AppRouteRegistry.matchesPath(route.path, homeUri.path),
    );

    if (!hasHomeRoute) {
      throw StateError(
        'Home route "$homePath" does not match an enabled route.',
      );
    }

    final initialUri = Uri.parse(initialLocation);

    final hasInitialRoute = enabledRoutes.any(
      (route) => AppRouteRegistry.matchesPath(route.path, initialUri.path),
    );

    if (!hasInitialRoute) {
      throw StateError(
        'Initial location "$initialLocation" does not match '
        'an enabled route.',
      );
    }
  }

  static void dispose() {
    final currentRouter = _router;
    final currentAuthRefresh = _authRefresh;

    _router = null;
    _authRefresh = null;

    currentRouter?.dispose();
    currentAuthRefresh?.dispose();
  }
}
