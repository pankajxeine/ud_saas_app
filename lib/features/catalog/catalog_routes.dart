import 'package:ud_sass_app/core/navigation/app_route_definition.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/core/config/environment.dart';

import 'package:ud_sass_app/features/catalog/bloc/catalog_event.dart';
import 'package:ud_sass_app/features/catalog/bloc/catalog_bloc.dart';
import 'pages/application/application.dart';
import 'pages/application/application_view.dart';

import 'pages/modules/modules.dart';

import 'pages/category/category.dart';
import 'services/catalog_service.dart';

class CatalogRoutes {
  CatalogRoutes._();
  static final List<AppRouteDefinition> staticRoutes = [
    AppRouteDefinition(
      name: 'applications',
      path: '/applications',
      builder: (context, state) {
        return BlocProvider<CatalogBloc>(
          create: (_) => CatalogBloc(
            CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
          )..add(LoadApplications()),
          child: const ApplicationsPage(),
        );
      },
      label: 'Applications',
      localizationKey: 'administration',
      section: 'Catalog',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'application_detail',
      path: '/applications/:application_id',
      builder: (context, state) {
        final applicationId = state.pathParameters['application_id']!;
        // return ApplicationDetailPage(applicationId: applicationId);
        return BlocProvider<CatalogBloc>(
          create: (_) => CatalogBloc(
            CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
          )..add(LoadApplicationDetail(applicationId)),
          child: ApplicationDetailPage(applicationId: applicationId),
        );
      },
      localizationKey: 'application_detail',
      label: 'Application Details',
      showInSidebar: false,
      showInRail: false,
      showInBottomBar: false,
    ),
    AppRouteDefinition(
      name: 'catalog_modules',
      path: '/catalog-modules',
      builder: (context, state) {
        return BlocProvider<CatalogBloc>(
          create: (_) => CatalogBloc(
            CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
          )..add(LoadModules()),
          child: const ModulesPage(),
        );
      },
      label: 'Modules',
      localizationKey: 'catalog-modules',
      section: 'Catalog',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'category',
      path: '/category',
      builder: (context, state) {
        return BlocProvider<CatalogBloc>(
          create: (_) => CatalogBloc(
            CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
          )..add(LoadCategories()),
          child: const CategoryPage(),
        );
      },
      label: 'Category',
      localizationKey: 'category',
      section: 'Catalog',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
  ];
}
