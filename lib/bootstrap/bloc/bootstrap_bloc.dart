import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/catalog/models/catalog_application.dart';
import '../../features/catalog/models/catalog_module.dart';
import '../../features/catalog/services/catalog_service.dart';
import '../bootstrap_cache_service.dart';

import 'bootstrap_event.dart';
import 'bootstrap_state.dart';

class AppBootstrapBloc extends Bloc<AppBootstrapEvent, AppBootstrapState> {
  final CatalogRepositoryImpl service;
  final BootstrapCacheService cache;

  AppBootstrapBloc({required this.service, required this.cache})
    : super(const AppBootstrapState()) {
    on<AppBootstrapRequested>(_onBootstrapRequested);
    on<ApplicationSelected>(_onApplicationSelected);
    on<AppBootstrapRefreshed>(_onBootstrapRefreshed);
    on<AppBootstrapCleared>(_onBootstrapCleared);
  }

  // Tracks the latest selected application request.
  // Prevents old network responses from replacing newer navigation state.
  int _navigationRequestId = 0;

  // ============================================================
  // Initial bootstrap after successful login
  // ============================================================

  Future<void> _onBootstrapRequested(
    AppBootstrapRequested event,
    Emitter<AppBootstrapState> emit,
  ) async {
    if (state.isLoading) return;

    await _loadBootstrap(emit);
  }

  // ============================================================
  // Cache-first bootstrap
  // ============================================================

  Future<void> _loadBootstrap(Emitter<AppBootstrapState> emit) async {
    emit(
      state.copyWith(
        status: BootstrapStatus.loading,
        isLoadingApplications: true,
        isLoadingNavigation: false,
        clearApplicationsError: true,
        clearNavigationError: true,
      ),
    );

    // ----------------------------------------------------------
    // 1. Load local cache first
    // ----------------------------------------------------------

    try {
      final cachedApplications = await cache.readApplications();
      final cachedSelectedId = await cache.readSelectedApplicationId();

      if (cachedApplications.isNotEmpty) {
        final cachedSelectedApplication = _findApplication(
          cachedApplications,
          cachedSelectedId,
        );

        final selectedApplication =
            cachedSelectedApplication ?? cachedApplications.first;

        final cachedModules = await cache.readModules(
          selectedApplication.applicationId,
        );

        emit(
          state.copyWith(
            applications: cachedApplications,
            selectedApplication: selectedApplication,
            modules: cachedModules,
            status: BootstrapStatus.success,
            isLoadingApplications: false,
            isLoadingNavigation: false,
            clearApplicationsError: true,
            clearNavigationError: true,
          ),
        );
      }
    } catch (error) {
      // A local cache failure must not prevent API bootstrap.
      // Continue with the server request.
    }

    // ----------------------------------------------------------
    // 2. Fetch fresh applications
    // ----------------------------------------------------------

    try {
      final applications = await service.applications();

      if (applications.isEmpty) {
        await cache.writeApplications(const []);

        emit(
          state.copyWith(
            applications: const [],
            clearSelectedApplication: true,
            clearNavigation: true,
            isLoadingApplications: false,
            isLoadingNavigation: false,
            status: BootstrapStatus.success,
            clearApplicationsError: true,
            clearNavigationError: true,
          ),
        );

        return;
      }

      // Retain the current selection if it still exists.
      // Otherwise, restore the cached selection if possible.
      final previousId =
          state.selectedApplicationId ??
          await _readCachedSelectedApplicationId();

      final selectedApplication =
          _findApplication(applications, previousId) ?? applications.first;

      // Persist fresh applications and selection.
      await _safeCacheWrite(() => cache.writeApplications(applications));

      await _safeCacheWrite(
        () =>
            cache.writeSelectedApplicationId(selectedApplication.applicationId),
      );

      emit(
        state.copyWith(
          applications: applications,
          selectedApplication: selectedApplication,
          clearNavigation: true,
          isLoadingApplications: false,
          isLoadingNavigation: true,
          clearApplicationsError: true,
          clearNavigationError: true,
        ),
      );

      // --------------------------------------------------------
      // 3. Load selected application's navigation
      // --------------------------------------------------------

      await _loadNavigation(selectedApplication.applicationId, emit);
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingApplications: false,
          isLoadingNavigation: false,
          status: state.applications.isEmpty
              ? BootstrapStatus.failure
              : BootstrapStatus.success,
          applicationsError: error.toString(),
        ),
      );
    }
  }

  // ============================================================
  // Load selected application's modules
  // ============================================================

  Future<void> _loadNavigation(
    String applicationId,
    Emitter<AppBootstrapState> emit,
  ) async {
    final requestId = ++_navigationRequestId;

    // ----------------------------------------------------------
    // 1. Load cached modules immediately
    // ----------------------------------------------------------

    try {
      final cachedModules = await cache.readModules(applicationId);

      // Do not update state if another application was selected.
      if (!_isCurrentNavigationRequest(requestId, applicationId)) {
        return;
      }

      emit(
        state.copyWith(
          modules: cachedModules,
          isLoadingNavigation: true,
          clearNavigationError: true,
        ),
      );
    } catch (_) {
      // Continue with the API request if cache is unavailable.
    }

    // ----------------------------------------------------------
    // 2. Fetch fresh modules
    // ----------------------------------------------------------

    try {
      final List<CatalogModule> modules = await service.modules(
        applicationId: applicationId,
      );

      // Ignore stale network responses.
      if (!_isCurrentNavigationRequest(requestId, applicationId)) {
        return;
      }

      await _safeCacheWrite(() => cache.writeModules(applicationId, modules));

      // Check again after the cache operation.
      if (!_isCurrentNavigationRequest(requestId, applicationId)) {
        return;
      }

      emit(
        state.copyWith(
          modules: modules,
          isLoadingNavigation: false,
          status: BootstrapStatus.success,
          clearNavigationError: true,
        ),
      );
    } catch (error) {
      if (!_isCurrentNavigationRequest(requestId, applicationId)) {
        return;
      }

      // Keep cached modules if available.
      // Do not clear usable navigation because the network failed.
      emit(
        state.copyWith(
          isLoadingNavigation: false,
          status: BootstrapStatus.success,
          navigationError: error.toString(),
        ),
      );
    }
  }

  // ============================================================
  // Change selected application
  // ============================================================

  Future<void> _onApplicationSelected(
    ApplicationSelected event,
    Emitter<AppBootstrapState> emit,
  ) async {
    final application = _findApplication(
      state.applications,
      event.applicationId,
    );

    if (application == null) return;

    if (state.selectedApplicationId == event.applicationId) {
      return;
    }

    // Invalidate any previous navigation request immediately.
    _navigationRequestId++;

    emit(
      state.copyWith(
        selectedApplication: application,
        clearNavigation: true,
        isLoadingNavigation: true,
        clearNavigationError: true,
        clearApplicationsError: true,
      ),
    );

    // Persist selection. Cache errors should not block navigation.
    await _safeCacheWrite(
      () => cache.writeSelectedApplicationId(event.applicationId),
    );

    // Cached modules appear first; fresh modules follow.
    await _loadNavigation(event.applicationId, emit);
  }

  // ============================================================
  // Refresh bootstrap
  // ============================================================

  Future<void> _onBootstrapRefreshed(
    AppBootstrapRefreshed event,
    Emitter<AppBootstrapState> emit,
  ) async {
    await _loadBootstrap(emit);
  }

  // ============================================================
  // Reload selected application's navigation
  // ============================================================

  Future<void> reloadNavigation(Emitter<AppBootstrapState> emit) async {
    final applicationId = state.selectedApplicationId;

    if (applicationId == null) return;

    await _loadNavigation(applicationId, emit);
  }

  // ============================================================
  // Logout / clear in-memory bootstrap
  // ============================================================

  Future<void> _onBootstrapCleared(
    AppBootstrapCleared event,
    Emitter<AppBootstrapState> emit,
  ) async {
    // Invalidate pending requests.
    _navigationRequestId++;

    // Reset application state.
    emit(AppBootstrapState.reset());

    // Intentionally do not delete persistent cache here.
    // Cache is user/tenant scoped, so it can be reused safely
    // when the same user signs in again on a private device.
    //
    // For shared devices, call cache.clearBootstrap() as part
    // of your logout policy.
  }

  // ============================================================
  // Helpers
  // ============================================================

  CatalogApplication? _findApplication(
    List<CatalogApplication> applications,
    String? applicationId,
  ) {
    if (applicationId == null) return null;

    for (final application in applications) {
      if (application.applicationId == applicationId) {
        return application;
      }
    }

    return null;
  }

  Future<String?> _readCachedSelectedApplicationId() async {
    try {
      return await cache.readSelectedApplicationId();
    } catch (_) {
      return null;
    }
  }

  bool _isCurrentNavigationRequest(int requestId, String applicationId) {
    return !isClosed &&
        requestId == _navigationRequestId &&
        state.selectedApplicationId == applicationId;
  }

  Future<void> _safeCacheWrite(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      // Cache failures should not break the application.
      // The server remains the source of truth.
    }
  }
}
