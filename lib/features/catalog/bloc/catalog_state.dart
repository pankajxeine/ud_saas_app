import '../models/catalog_application.dart';
import '../models/catalog_category.dart';
import '../models/catalog_module.dart';
import '../models/catalog_feature.dart';
import '../models/catalog_navigation.dart';
import '../models/catalog_navigation_surface.dart';

class CatalogState {
  final bool loading;
  final bool saving;
  final String? error;
  final String? selectedApplicationId;
  final String? selectedModuleId;
  final String? selectedCategoryId;

  final List<CatalogApplication> applications;
  final List<CatalogModuleCategory> categories;
  final List<CatalogModule> modules;

  final CatalogApplication? selectedApplication;
  final CatalogModule? selectedModule;
  final CatalogModuleCategory? selectedCategory;

  final List<CatalogNavigation> navigation;
  final List<CatalogNavigationSurface> surfaces;
  final List<CatalogFeature> features;

  const CatalogState({
    this.loading = false,
    this.saving = false,
    this.error,
    this.selectedApplicationId,
    this.selectedModuleId,
    this.selectedCategoryId,
    this.applications = const [],
    this.categories = const [],
    this.modules = const [],
    this.navigation = const [],
    this.surfaces = const [],
    this.features = const [],
    this.selectedApplication,
    this.selectedModule,
    this.selectedCategory,
  });

  CatalogState copyWith({
    bool? loading,
    bool? saving,
    String? error,
    bool clearError = false,
    String? selectedApplicationId,
    bool clearApplication = false,
    String? selectedModuleId,
    bool clearModuleId = false,
    bool clearCategoryId = false,
    bool clearSelectedCategory = false,
    List<CatalogApplication>? applications,
    List<CatalogModuleCategory>? categories,
    List<CatalogModule>? modules,
    CatalogModule? selectedModule,
    bool clearSelectedModule = false,
    List<CatalogNavigation>? navigation,
    List<CatalogNavigationSurface>? surfaces,
    List<CatalogFeature>? features,
    CatalogApplication? selectedApplication,
    CatalogModuleCategory? selectedCategory,
    String? selectedCategoryId,
  }) => CatalogState(
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    error: clearError ? null : error ?? this.error,
    selectedApplicationId: clearApplication
        ? null
        : selectedApplicationId ?? this.selectedApplicationId,
    selectedModuleId: clearModuleId
        ? null
        : selectedModuleId ?? this.selectedModuleId,
    applications: applications ?? this.applications,
    categories: categories ?? this.categories,
    modules: modules ?? this.modules,
    selectedModule: clearSelectedModule
        ? null
        : selectedModule ?? this.selectedModule,
    navigation: navigation ?? this.navigation,
    surfaces: surfaces ?? this.surfaces,
    features: features ?? this.features,
    selectedApplication: selectedApplication ?? this.selectedApplication,
    selectedCategory: clearSelectedCategory
        ? null
        : selectedCategory ?? this.selectedCategory,
    selectedCategoryId: clearCategoryId
        ? null
        : selectedCategoryId ?? this.selectedCategoryId,
  );
}
