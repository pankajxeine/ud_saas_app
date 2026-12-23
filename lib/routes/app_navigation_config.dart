import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/auth/core/contracts/interactive_auth_repository.dart';
import 'package:ud_sass_app/auth/core/contracts/oauth_transaction_store.dart';
import 'package:ud_sass_app/features/catalog/pages/application/application.dart';

import '../di/injection.dart';
// Core navigation
import '../core/navigation/app_route_definition.dart';
import '../core/navigation/app_route_registry.dart';
import '../metadata_engine/dynamic_module_page.dart';
// import '../di/injection.dart';

// Global BLoCs
import '../features/catalog/bloc/catalog_bloc.dart';
import '../features/catalog/bloc/catalog_event.dart';

// Common pages
import '../features/settings/settings_page.dart';
import '../features/products/product_list_page.dart';

// Auth Pages
import '../auth/login_page.dart';
import '../auth/module/pages/auth_callback_page.dart';

// Example pages
import '../features/example/data_grid_page.dart';
import '../features/example/generic_crud_demo_page.dart';

// Catalog routes
import '../features/catalog/catalog_routes.dart';

// Metadata routes
import '../metadata_designer/metadata_router.dart';

// Metadata designer pages (database-driven page types)
import '../metadata_designer/modules/modules.dart';
import '../metadata_designer/modules/add_module_page.dart';
import '../metadata_designer/module/module.dart';
import '../metadata_designer/module/add_module_version_page.dart';
import '../metadata_designer/module_version/module_version.dart';

class AppNavigationConfig {
  AppNavigationConfig._();

  // ---------------------------------------------------------------------------
  // Route names
  // ---------------------------------------------------------------------------

  static const dashboard = 'dashboard';
  static const application = 'application';
  static const contacts = 'contacts';
  static const contactDetail = 'contact-detail';
  static const orders = 'orders';
  static const users = 'users';
  static const settings = 'settings';
  static const login = 'login';
  static const crudDemo = 'crud-demo';

  // ---------------------------------------------------------------------------
  // Static routes
  // ---------------------------------------------------------------------------

  static final List<AppRouteDefinition> staticRoutes = [
    // -------------------------------------------------------------------------
    // Dashboard
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: dashboard,
      path: '/dashboard',
      builder: (context, state) {
        final bloc = context.read<CatalogBloc>();

        if (bloc.state.applications.isEmpty && !bloc.state.loading) {
          bloc.add(LoadApplications());
        }

        return const ApplicationsPage();
      },
      localizationKey: 'dashboard',
      label: 'Dashboard',
      icon: 0xe871,
      showInSidebar: true,
      showInRail: true,
      showInBottomBar: true,
      bottomBarOrder: 1,
    ),

    // -------------------------------------------------------------------------
    // Authentication
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: login,
      path: '/login',
      builder: (context, state) =>
          LoginPage(returnTo: state.uri.queryParameters['from']),
      label: 'Login',
      requiresAuth: false,
      showInBreadcrumb: false,
    ),
    AppRouteDefinition(
      name: 'auth-callback',
      path: '/auth/callback',
      builder: (context, state) => AuthCallbackPage(
        repository: sl<InteractiveAuthRepository>(),
        transactionStore: sl<OAuthTransactionStore>(),
      ),
      label: 'Authentication callback',
      requiresAuth: false,
      showInBreadcrumb: false,
    ),

    // -------------------------------------------------------------------------
    // Orders
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: orders,
      path: '/orders',
      builder: (context, state) => const ProductListPage(),
      label: 'Orders',
      section: 'Sales',
      localizationKey: 'orders',
      icon: 0xeb14,
      showInSidebar: true,
      showInRail: true,
      showInBottomBar: true,
      bottomBarOrder: 3,
    ),

    // -------------------------------------------------------------------------
    // Users
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: users,
      path: '/users',
      builder: (context, state) => const DataGridPage(),
      label: 'Users',
      localizationKey: 'administration',
      section: 'Administration',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),

    // -------------------------------------------------------------------------
    // Settings
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: settings,
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
      label: 'Settings',
      localizationKey: 'settings',
      icon: 0xe8b8,
      showInSidebar: true,
      showInRail: true,
    ),

    // -------------------------------------------------------------------------
    // CRUD Demo
    // -------------------------------------------------------------------------
    AppRouteDefinition(
      name: crudDemo,
      path: '/crud-demo',
      builder: (context, state) => const GenericCrudDemoPage(),
      label: 'CRUD Demo',
      requiresAuth: true,
      showInSidebar: true,
      showInRail: false,
      showInBreadcrumb: false,
    ),

    // -------------------------------------------------------------------------
    // Feature routes
    // -------------------------------------------------------------------------
    ...CatalogRoutes.staticRoutes,

    AppRouteDefinition(
      name: 'entity',
      path: '/entity/:module_meta_id',
      builder: (context, state) {
        final moduleMetaId = state.pathParameters['module_meta_id'];
        if (moduleMetaId == null || moduleMetaId.isEmpty) {
          throw StateError(
            'Module metadata ID is missing from the entity route.',
          );
        }
        return DynamicModulesPage(
          key: ValueKey('entity-$moduleMetaId'),
          moduleMetaId: moduleMetaId,
        );
      },
      label: 'Entity',
      showInSidebar: true,
      showInRail: false,
      showInBottomBar: false,
      showInBreadcrumb: false,
    ),

    ...MetadataRoutes.staticRoutes,
  ];

  // ---------------------------------------------------------------------------
  // Dynamic page builders
  // ---------------------------------------------------------------------------

  /// Resolves database pageType values to Flutter widgets.
  ///
  /// These page types are registered once and reused by dynamic routes.
  static void registerPageBuilders({bool replace = false}) {
    AppRouteRegistry.registerPageTypes({
      // -----------------------------------------------------------------------
      // Metadata modules list
      // -----------------------------------------------------------------------
      'modules': (context, state, config) {
        return const MetadataModules();
      },

      // -----------------------------------------------------------------------
      // Create metadata module
      // -----------------------------------------------------------------------
      'createModule': (context, state, config) {
        return const AddModulePage();
      },

      // -----------------------------------------------------------------------
      // Create metadata module version
      // -----------------------------------------------------------------------
      'createVersion': (context, state, config) {
        final segments = state.uri.pathSegments;

        if (segments.length < 5) {
          throw StateError(
            'Module ID is missing from the create version route.',
          );
        }

        final moduleId = segments[2];

        return AddModuleVersionPage(moduleId: moduleId);
      },

      // -----------------------------------------------------------------------
      // Metadata module detail
      // -----------------------------------------------------------------------
      'module': (context, state, config) {
        final segments = state.uri.pathSegments;

        if (segments.length < 3) {
          throw StateError(
            'Module ID is missing from the module detail route.',
          );
        }

        final moduleId = segments[2];

        debugPrint('Metadata module ID: $moduleId');

        return MetadataModule(
          key: ValueKey('metadata-module-$moduleId'),
          moduleId: moduleId,
        );
      },

      // -----------------------------------------------------------------------
      // Metadata module version detail
      // -----------------------------------------------------------------------
      'moduleVersion': (context, state, config) {
        final segments = state.uri.pathSegments;

        if (segments.length < 5) {
          throw StateError(
            'Module ID or version ID is missing from the version route.',
          );
        }

        final moduleId = segments[2];
        final versionId = segments[4];

        debugPrint('Metadata module ID: $moduleId, Version ID: $versionId');

        return MetadataVersionDesign(
          key: ValueKey('metadata-version-$moduleId-$versionId'),
          moduleId: moduleId,
          versionId: versionId,
        );
      },

      'entity': (context, state, config) {
        final moduleMetaId =
            state.pathParameters['module_meta_id'] ??
            config['module_meta_id']?.toString();
        if (moduleMetaId == null || moduleMetaId.isEmpty) {
          throw StateError(
            'Module metadata ID is missing from the entity route.',
          );
        }
        return DynamicModulesPage(
          key: ValueKey('entity-$moduleMetaId'),
          moduleMetaId: moduleMetaId,
        );
      },
    }, replace: replace);
  }

  // ---------------------------------------------------------------------------
  // Build all routes
  // ---------------------------------------------------------------------------

  static List<AppRouteDefinition> buildRoutes({
    List<dynamic> dynamicJson = const [],
  }) {
    final dynamicRoutes = AppRouteRegistry.fromJsonList(dynamicJson);

    final routes = <AppRouteDefinition>[...staticRoutes, ...dynamicRoutes];

    AppRouteRegistry.validate(routes);

    return routes;
  }

  // ---------------------------------------------------------------------------
  // Database-driven route definitions
  // ---------------------------------------------------------------------------

  static List<AppRouteDefinition> dynamicRoutesFromJson(
    List<Map<String, dynamic>> json,
  ) {
    return AppRouteRegistry.fromJsonList(json);
  }

  // ---------------------------------------------------------------------------
  // Route getters
  // ---------------------------------------------------------------------------

  static AppRouteDefinition get dashboardRoute {
    return staticRoutes.firstWhere((route) => route.name == dashboard);
  }
}
