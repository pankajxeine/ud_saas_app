import 'package:ud_sass_app/core/navigation/app_route_definition.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ud_sass_app/features/catalog/bloc/catalog_event.dart';
import 'package:ud_sass_app/features/catalog/bloc/catalog_bloc.dart';
import 'pages/application/application.dart';
import 'pages/application/application_view.dart';

// import 'pages/modules/catalog_modules_view.dart';
import 'pages/modules/catalog_module_details.dart';
import 'pages/modules/catalog_modules.dart';
import 'pages/category/category.dart';
import 'pages/category/category_view.dart';

class CatalogRoutes {
  CatalogRoutes._();
  static final List<AppRouteDefinition> staticRoutes = [
    AppRouteDefinition(
      name: 'applications',
      path: '/applications',
      builder: (context, state) {
        context.read<CatalogBloc>().add(LoadApplications());
        return const ApplicationsPage();
      },
      label: 'Applications',
      localizationKey: 'administration',
      section: 'Catalog',
      usesCatalogBloc: true,
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'application_detail',
      path: '/applications/:application_id',
      builder: (context, state) {
        final applicationId = state.pathParameters['application_id']!;
        context.read<CatalogBloc>().add(LoadApplicationDetail(applicationId));
        return ApplicationDetailPage(applicationId: applicationId);
      },
      parentName: 'applications',
      localizationKey: 'application_detail',
      label: 'Application Details',
      usesCatalogBloc: true,
      showInSidebar: false,
      showInRail: false,
      showInBottomBar: false,
    ),
    AppRouteDefinition(
      name: 'catalog_modules',
      path: '/catalog-modules',
      builder: (context, state) {
        context.read<CatalogBloc>().add(LoadModules());
        return const ModulesPage();
      },
      label: 'Modules',
      localizationKey: 'catalog-modules',
      section: 'Catalog',
      usesCatalogBloc: true,
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'catalog_modules_detail',
      path: '/catalog-modules/:modules_id',
      builder: (context, state) {
        final modulesId = state.pathParameters['modules_id']!;
        final catalogBloc = context.read<CatalogBloc>();
        if (catalogBloc.state.modules.isEmpty) {
          catalogBloc.add(LoadModules());
        }
        catalogBloc.add(SelectModule(modulesId));
        return CatalogModulesView(selectedModuleId: modulesId);
      },
      parentName: 'catalog_modules',
      localizationKey: 'catalog_modules_detail',
      label: 'Catalog Details',
      section: 'Catalog',
      usesCatalogBloc: true,
      showInSidebar: false,
      showInRail: false,
      showInBottomBar: false,
    ),
    AppRouteDefinition(
      name: 'catalog_category',
      path: '/catalog-category',
      builder: (context, state) {
        context.read<CatalogBloc>().add(LoadCategories());
        return const CategoryPage();
      },
      label: 'Category',
      localizationKey: 'category',
      section: 'Catalog',
      usesCatalogBloc: true,
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'catalog-categorydetail',
      path: '/catalog-category/:category_id',
      builder: (context, state) {
        final categoryId = state.pathParameters['category_id']!;
        final catalogBloc = context.read<CatalogBloc>();
        if (catalogBloc.state.categories.isEmpty) {
          catalogBloc.add(LoadCategories());
        }
        catalogBloc.add(SelectCategory(categoryId));
        return CatalogCategoriesView(selectedCategoryId: categoryId);
      },
      parentName: 'catalog_category',
      localizationKey: 'catalog_category_detail',
      label: 'Catalog Details',
      section: 'Catalog',
      usesCatalogBloc: true,
      showInSidebar: false,
      showInRail: false,
      showInBottomBar: false,
    ),
  ];
}
