import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/utils/application_context.dart';
import '../repository/catalog_repository.dart';
import 'catalog_event.dart';
import 'catalog_state.dart';
import '../models/catalog_feature.dart';
// import '../models/catalog_application.dart';
// import '../models/catalog_category.dart';
// import '../models/catalog_module.dart';
// import '../models/catalog_navigation.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final CatalogRepository repository;
  final log = AppLogger.getLogger('MetadataBloc');
  CatalogBloc(this.repository) : super(const CatalogState()) {
    on<LoadApplications>(_loadApplications);
    on<SelectApplication>(_selectApplication);
    on<LoadApplicationDetail>(_onLoadApplicationDetail);
    on<SaveApplication>(_saveApplication);
    on<DeleteApplication>(_deleteApplication);

    on<LoadCategories>(_loadCategories);
    on<SaveCategory>(_saveCategory);
    on<DeleteCategory>(_deleteCategory);
    on<SelectCategory>(_selectCategory);

    on<LoadModules>(_loadModules);
    on<SelectModule>(_selectModule);
    on<SaveModule>(_saveModule);
    on<DeleteModule>(_deleteModule);

    on<LoadModuleNavigation>(_loadNavigation);
    on<SaveNavigation>(_saveNavigation);
    on<DeleteNavigation>(_deleteNavigation);

    on<LoadNavigationSurfaces>(_loadSurfaces);
    on<SaveModuleFeatures>(_saveFeatures);

    on<FilterApplicationByCategory>(_onFilterApplicationByCategory);

    on<FilterApplicationByModule>(_onFilterApplicationByModule);

    on<ClearApplicationFilters>(_onClearApplicationFilters);
  }

  Future<void> _run(
    Emitter<CatalogState> emit,
    Future<void> Function() action, {
    bool saving = false,
  }) async {
    emit(state.copyWith(loading: !saving, saving: saving, clearError: true));
    try {
      await action();
    } catch (e) {
      emit(state.copyWith(loading: false, saving: false, error: e.toString()));
    }
  }

  Future<void> _loadApplications(
    LoadApplications event,
    Emitter<CatalogState> emit,
  ) async {
    if (!event.force && state.applications.isNotEmpty) {
      return;
    }

    await _run(emit, () async {
      final result = await repository.applications();
      emit(
        state.copyWith(applications: result, loading: false, clearError: true),
      );
    });
  }

  Future<void> _onLoadApplicationDetail(
    LoadApplicationDetail event,
    Emitter<CatalogState> emit,
  ) async {
    log.info(
      "_onLoadApplicationDetail -> application selected id: ${event.applicationId}",
    );

    emit(
      state.copyWith(
        selectedApplicationId: event.applicationId,
        loading: true,
        error: null,
        selectedApplication: null,
      ),
    );

    try {
      final application = await repository.applicationById(event.applicationId);

      emit(
        state.copyWith(
          selectedApplication: application,
          selectedApplicationId: event.applicationId,
          loading: false,
          error: null,
        ),
      );
    } catch (error, stackTrace) {
      log.error("_onLoadApplicationDetail failed: $error $stackTrace");

      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }

  Future<void> _selectApplication(
    SelectApplication event,
    Emitter<CatalogState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedApplicationId: event.id,
        clearApplication: event.id == null,
        clearModuleId: true,
        clearSelectedModule: true,
        categories: const [],
        modules: const [],
        navigation: const [],
        features: const [],
      ),
    );
    if (event.id == null) return;
    add(LoadCategories(force: true));
    add(LoadModules(force: true));
  }

  Future<void> _saveApplication(
    SaveApplication event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    await repository.saveApplication(event.data, id: event.id);
    final result = await repository.applications();
    emit(
      state.copyWith(
        applications: result,
        loading: false,
        saving: false,
        clearError: true,
      ),
    );
  }, saving: true);

  Future<void> _deleteApplication(
    DeleteApplication event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    await repository.deleteApplication(event.id);
    final result = await repository.applications();
    emit(
      state.copyWith(
        applications: result,
        loading: false,
        saving: false,
        clearError: true,
      ),
    );
  }, saving: true);

  Future<void> _loadCategories(
    LoadCategories event,
    Emitter<CatalogState> emit,
  ) async {
    if (!event.force && state.categories.isNotEmpty) {
      return;
    }

    await _run(emit, () async {
      final applicationId = await ApplicationContext.applicationId(
        stateApplicationId: state.selectedApplicationId,
      );
      final result = await repository.categories(applicationId: applicationId);
      emit(state.copyWith(categories: result, loading: false));
    });
  }

  Future<void> _saveCategory(SaveCategory event, Emitter<CatalogState> emit) =>
      _run(emit, () async {
        await repository.saveCategory(event.data, id: event.id);
        final applicationId = await ApplicationContext.applicationId(
          stateApplicationId: state.selectedApplicationId,
        );
        final result = await repository.categories(
          applicationId: applicationId,
        );
        emit(state.copyWith(categories: result, loading: false, saving: false));
      }, saving: true);

  Future<void> _deleteCategory(
    DeleteCategory event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    await repository.deleteCategory(event.id);
    final applicationId = await ApplicationContext.applicationId(
      stateApplicationId: state.selectedApplicationId,
    );
    final result = await repository.categories(applicationId: applicationId);
    emit(state.copyWith(categories: result, loading: false, saving: false));
  }, saving: true);

  Future<void> _selectCategory(
    SelectCategory event,
    Emitter<CatalogState> emit,
  ) async {
    if (event.id == null) {
      emit(state.copyWith(clearCategoryId: true, clearSelectedCategory: true));
      return;
    }

    emit(
      state.copyWith(
        selectedCategoryId: event.id,
        loading: true,
        clearError: true,
      ),
    );

    try {
      final category = await repository.categoryById(event.id!);
      //final navigation = await repository.navigation(moduleId: event.id!);

      emit(
        state.copyWith(
          selectedCategory: category,
          // navigation: navigation,
          loading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> _loadModules(
    LoadModules event,
    Emitter<CatalogState> emit,
  ) async {
    if (!event.force && state.modules.isNotEmpty) {
      return;
    }

    await _run(emit, () async {
      final applicationId = await ApplicationContext.applicationId(
        stateApplicationId: state.selectedApplicationId,
      );
      final result = await repository.modules(applicationId: applicationId);
      emit(state.copyWith(modules: result, loading: false));
    });
  }

  Future<void> _selectModule(
    SelectModule event,
    Emitter<CatalogState> emit,
  ) async {
    if (event.id == null) {
      emit(
        state.copyWith(
          clearModuleId: true,
          clearSelectedModule: true,
          navigation: const [],
          features: const [],
        ),
      );
      return;
    }

    // for (final module in state.modules) {
    //   if (module.moduleId == event.id) {
    //     emit(
    //       state.copyWith(
    //         selectedModuleId: event.id,
    //         selectedModule: module,
    //         loading: false,
    //         clearError: true,
    //       ),
    //     );
    //     return;
    //   }
    // }

    emit(
      state.copyWith(
        selectedModuleId: event.id,
        loading: true,
        clearError: true,
      ),
    );

    try {
      final module = await repository.moduleById(event.id!);
      //final navigation = await repository.navigation(moduleId: event.id!);

      emit(
        state.copyWith(
          selectedModule: module,
          // navigation: navigation,
          loading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> _saveModule(SaveModule event, Emitter<CatalogState> emit) =>
      _run(emit, () async {
        final saved = await repository.saveModule(event.data, id: event.id);
        final applicationId = await ApplicationContext.applicationId(
          stateApplicationId: state.selectedApplicationId,
        );
        final result = await repository.modules(applicationId: applicationId);
        emit(
          state.copyWith(
            modules: result,
            selectedModule: saved,
            selectedModuleId: saved.moduleId,
            loading: false,
            saving: false,
          ),
        );
      }, saving: true);

  Future<void> _deleteModule(DeleteModule event, Emitter<CatalogState> emit) =>
      _run(emit, () async {
        await repository.deleteModule(event.id);
        final applicationId = await ApplicationContext.applicationId(
          stateApplicationId: state.selectedApplicationId,
        );
        final result = await repository.modules(applicationId: applicationId);
        emit(
          state.copyWith(
            modules: result,
            clearSelectedModule: true,
            clearModuleId: true,
            navigation: const [],
            loading: false,
            saving: false,
          ),
        );
      }, saving: true);

  Future<void> _loadNavigation(
    LoadModuleNavigation event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    final result = await repository.navigation(moduleId: event.moduleId);
    emit(state.copyWith(navigation: result, loading: false));
  });

  Future<void> _saveNavigation(
    SaveNavigation event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    await repository.saveNavigation(event.data, id: event.id);
    final moduleId = state.selectedModuleId;
    final result = moduleId == null
        ? <dynamic>[]
        : await repository.navigation(moduleId: moduleId);
    emit(
      state.copyWith(navigation: result.cast(), loading: false, saving: false),
    );
  }, saving: true);

  Future<void> _deleteNavigation(
    DeleteNavigation event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    await repository.deleteNavigation(event.id);
    final moduleId = state.selectedModuleId;
    final result = moduleId == null
        ? <dynamic>[]
        : await repository.navigation(moduleId: moduleId);
    emit(
      state.copyWith(navigation: result.cast(), loading: false, saving: false),
    );
  }, saving: true);

  Future<void> _loadSurfaces(
    LoadNavigationSurfaces event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    final result = await repository.navigationSurfaces();
    emit(state.copyWith(surfaces: result, loading: false));
  });

  Future<void> _saveFeatures(
    SaveModuleFeatures event,
    Emitter<CatalogState> emit,
  ) => _run(emit, () async {
    final features = event.features.cast<CatalogFeature>();
    await repository.saveModuleFeatures(event.moduleId, features);
    emit(state.copyWith(features: features, loading: false, saving: false));
  }, saving: true);

  void _onFilterApplicationByCategory(
    FilterApplicationByCategory event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(selectedCategoryId: event.category));
  }

  void _onFilterApplicationByModule(
    FilterApplicationByModule event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(selectedModuleId: event.module));
  }

  void _onClearApplicationFilters(
    ClearApplicationFilters event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(selectedCategoryId: null, selectedModule: null));
  }
}
