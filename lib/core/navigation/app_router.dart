import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_route_definition.dart';
import 'app_route_registry.dart';

import '../layouts/app_layout.dart';
import '../layouts/layout/app_layout_config.dart';
// import '../utils/security_utils.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create({
    required List<AppRouteDefinition> routes,
    required String initialLocation,
    required FutureOr<bool> Function() isLoggedIn,
    // required FutureOr<bool> Function() isTokenExpired,
    Listenable? refreshListenable,
    GlobalKey<NavigatorState>? navigatorKey,
    List<NavigatorObserver> observers = const [],
    String loginPath = '/login',
    String homePath = '/dashboard',
    String callbackPath = '/auth/callback',
  }) {
    // ------------------------------------------------------------
    // Validate routes
    // ------------------------------------------------------------
    AppRouteRegistry.validate(routes);

    final enabledRoutes = routes.where((route) => route.enabled).toList();

    // ------------------------------------------------------------
    // Separate public and protected routes
    // ------------------------------------------------------------
    final publicRoutes = enabledRoutes
        .where((route) => !route.requiresAuth)
        .toList();

    final protectedRoutes = enabledRoutes
        .where((route) => route.requiresAuth)
        .toList();

    // ------------------------------------------------------------
    // Validate essential public routes
    // ------------------------------------------------------------
    final callbackRouteExists = publicRoutes.any(
      (route) => route.path == callbackPath,
    );

    if (!callbackRouteExists) {
      throw StateError(
        'OAuth callback route "$callbackPath" must exist '
        'and requiresAuth must be false.',
      );
    }

    final loginRouteExists = publicRoutes.any(
      (route) => route.path == loginPath,
    );

    if (!loginRouteExists) {
      throw StateError(
        'Login route "$loginPath" must exist '
        'and requiresAuth must be false.',
      );
    }

    // ------------------------------------------------------------
    // Router diagnostics
    // ------------------------------------------------------------
    debugPrint('========== APP ROUTER ==========');
    debugPrint('Initial location: $initialLocation');
    debugPrint('Login path: $loginPath');
    debugPrint('Callback path: $callbackPath');
    debugPrint('Home path: $homePath');

    debugPrint('Public routes: ${publicRoutes.map((e) => e.path).toList()}');

    debugPrint(
      'Protected routes: ${protectedRoutes.map((e) => e.path).toList()}',
    );

    debugPrint('================================');

    // ------------------------------------------------------------
    // GoRouter route configuration
    // ------------------------------------------------------------
    final goRoutes = <RouteBase>[
      // Public routes: login, callback, forgot password, etc.
      ...AppRouteRegistry.toGoRoutes(publicRoutes),

      // Protected application routes.
      if (protectedRoutes.isNotEmpty)
        ShellRoute(
          builder: (context, state, child) {
            return AppLayout(
              body: child,
              routesList: protectedRoutes,
              config: const AppLayoutConfig(
                showAppBar: true,
                useBackgroundGradient: true,
                useSurfaceGradient: true,
              ),
            );
          },
          routes: AppRouteRegistry.toGoRoutes(protectedRoutes),
        ),
    ];

    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: initialLocation,
      observers: observers,
      refreshListenable: refreshListenable,
      routes: goRoutes,

      // ----------------------------------------------------------
      // Authentication redirect
      // ----------------------------------------------------------
      redirect: (context, state) async {
        final currentPath = state.uri.path;
        final location = state.matchedLocation;

        debugPrint('========== ROUTER REDIRECT ==========');
        debugPrint('Requested URI: ${state.uri}');
        debugPrint('Requested path: $currentPath');
        debugPrint('Matched location: $location');

        final isCallback =
            location == callbackPath || currentPath == callbackPath;

        final isLogin = location == loginPath || currentPath == loginPath;

        // --------------------------------------------------------
        // 1. OAuth callback must be processed first.
        //
        // Do not check token expiration here.
        // The callback page must receive the authorization code
        // and dispatch AuthAuthorizationCallbackReceived.
        // --------------------------------------------------------
        if (isCallback) {
          debugPrint('OAuth callback detected. Skipping auth redirect.');
          return null;
        }

        final authenticated = await isLoggedIn();

        print("****** authenticated : $authenticated");
        // --------------------------------------------------------
        // 4. Identify public routes.
        // --------------------------------------------------------
        final isPublicRoute = publicRoutes.any(
          (route) => AppRouteRegistry.matchesPath(route.path, currentPath),
        );

        // --------------------------------------------------------
        // 5. Unauthenticated users.
        // --------------------------------------------------------
        if (!authenticated) {
          if (isPublicRoute) {
            return null;
          }

          return Uri(
            path: loginPath,
            queryParameters: {'from': state.uri.toString()},
          ).toString();
        }

        // --------------------------------------------------------
        // 6. Authenticated users visiting login.
        // --------------------------------------------------------
        if (isLogin) {
          final requestedPath = state.uri.queryParameters['from'];

          if (_isSafeInternalPath(
            requestedPath,
            loginPath: loginPath,
            callbackPath: callbackPath,
          )) {
            return requestedPath;
          }

          return homePath;
        }

        // --------------------------------------------------------
        // 7. Authenticated user can access protected routes.
        // --------------------------------------------------------
        debugPrint('User authenticated. Navigation allowed.');

        return null;
      },
    );
  }

  // --------------------------------------------------------------
  // Safe internal redirect validation
  // --------------------------------------------------------------
  static bool _isSafeInternalPath(
    String? path, {
    required String loginPath,
    required String callbackPath,
  }) {
    if (path == null || path.isEmpty) {
      return false;
    }

    final uri = Uri.tryParse(path);

    if (uri == null) {
      return false;
    }

    if (!path.startsWith('/') || path.startsWith('//')) {
      return false;
    }

    if (uri.hasScheme || uri.hasAuthority) {
      return false;
    }

    if (uri.path == loginPath || uri.path == callbackPath) {
      return false;
    }

    return true;
  }
}
