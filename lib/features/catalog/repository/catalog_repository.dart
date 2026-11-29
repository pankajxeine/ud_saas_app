import '../models/catalog_application.dart';
import '../models/catalog_category.dart';
import '../models/catalog_module.dart';
import '../models/catalog_feature.dart';
import '../models/catalog_navigation.dart';
import '../models/catalog_navigation_surface.dart';

abstract class CatalogRepository {
  Future<List<CatalogApplication>> applications();
  Future<CatalogApplication> applicationById(String id);
  Future<CatalogApplication> saveApplication(
    Map<String, dynamic> data, {
    String? id,
  });
  Future<void> deleteApplication(String id);

  Future<List<CatalogModuleCategory>> categories({String? applicationId});
  Future<CatalogModuleCategory> categoryById(String id);
  Future<CatalogModuleCategory> saveCategory(
    Map<String, dynamic> data, {
    String? id,
  });
  Future<void> deleteCategory(String id);

  Future<List<CatalogModule>> modules({
    String? applicationId,
    String? categoryId,
  });
  Future<CatalogModule> moduleById(String id);
  Future<CatalogModule> saveModule(Map<String, dynamic> data, {String? id});
  Future<void> deleteModule(String id);

  Future<List<CatalogNavigation>> navigation({required String moduleId});
  Future<CatalogNavigation> navigationById(String id);
  Future<CatalogNavigation> saveNavigation(
    Map<String, dynamic> data, {
    String? id,
  });
  Future<void> deleteNavigation(String id);

  Future<List<CatalogNavigationSurface>> navigationSurfaces();
  Future<void> saveModuleFeatures(
    String moduleId,
    List<CatalogFeature> features,
  );
}
