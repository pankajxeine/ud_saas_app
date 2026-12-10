import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/api/rest_api.dart';
import 'package:ud_sass_app/core/database/app_database.dart';
import 'package:ud_sass_app/core/database/local_cache_service.dart';
import 'package:ud_sass_app/core/database/reference_cache_service.dart';
import 'package:ud_sass_app/bootstrap/bootstrap_cache_service.dart';
import 'package:ud_sass_app/bootstrap/bloc/bootstrap_bloc.dart';

// Layout
import 'package:ud_sass_app/core/layouts/bloc/navigation/navigation_cubit.dart';
import 'package:ud_sass_app/core/layouts/bloc/layout/layout_cubit.dart';

// Authentication
import 'package:ud_sass_app/features/auth/service/auth_service.dart';
import 'package:ud_sass_app/features/auth/bloc/auth_login_bloc.dart';

// Catalog
import 'package:ud_sass_app/features/catalog/bloc/catalog_bloc.dart';
import 'package:ud_sass_app/features/catalog/repository/catalog_repository.dart';
import 'package:ud_sass_app/features/catalog/services/catalog_service.dart';

// Metadata
import '../metadata_designer/bloc/metadata_bloc.dart';
import '../metadata_designer/repository/metadata_repository.dart';
import '../metadata_engine/repository/module_metadata_repository.dart';
import '../metadata_engine/repository/module_record_repository.dart';
import '../metadata_engine/repository/module_crud_store.dart';

// Routes
import 'package:ud_sass_app/routes/route_repository.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // ============================================================
  // CORE
  // ============================================================

  final pref = await SharedPreferences.getInstance();

  sl.registerSingleton<SharedPreferences>(pref);

  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<LocalCacheService>(
    () => LocalCacheService(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<ReferenceCacheService>(
    () => ReferenceCacheService(sl<LocalCacheService>()),
  );
  sl.registerLazySingleton<BootstrapCacheService>(
    () => BootstrapCacheService(sl<LocalCacheService>()),
  );

  // ============================================================
  // SERVICES
  // ============================================================

  sl.registerLazySingleton<AuthService>(
    () => AuthService(baseUrl: ProfileConstants.api.toString()),
  );

  // ============================================================
  // REPOSITORIES
  // ============================================================

  sl.registerLazySingleton<RestApi>(
    () => RestApi(baseUrl: ProfileConstants.api.toString()),
  );

  sl.registerLazySingleton<MetadataRepository>(
    () => LocalMetadataRepository(
      baseUrl: ProfileConstants.api.toString(),
      restApi: sl<RestApi>(),
    ),
  );

  sl.registerLazySingleton<ModuleMetadataCache>(() => ModuleMetadataCache());

  sl.registerLazySingleton<ModuleMetadataRepository>(
    () => ModuleMetadataRepository(
      source: sl<MetadataRepository>(),
      cache: sl<ModuleMetadataCache>(),
      tenantId: '',
    ),
  );

  sl.registerLazySingleton<ModuleRecordRepository>(
    () => RestModuleRecordRepository(api: sl<RestApi>()),
  );

  sl.registerLazySingleton<ModuleCrudStore>(() => ModuleCrudStore());

  sl.registerLazySingleton<RouteRepository>(() => RouteRepository());

  // ============================================================
  // CATALOG
  // ============================================================

  // Register CatalogService if CatalogBloc depends on it.
  // Adjust constructor arguments according to your actual class.
  //
  sl.registerLazySingleton<CatalogRepositoryImpl>(
    () => CatalogRepositoryImpl(
      baseUrl: ProfileConstants.api.toString(),
      referenceCache: sl<ReferenceCacheService>(),
    ),
  );
  sl.registerLazySingleton<CatalogRepository>(() => sl<CatalogRepositoryImpl>());

  // ============================================================
  // GLOBAL CUBITS
  // ============================================================

  sl.registerLazySingleton<NavigationCubit>(() => NavigationCubit());

  sl.registerLazySingleton<LayoutCubit>(() => LayoutCubit());

  // ThemeCubit is initialized separately in main.dart.

  // ============================================================
  // GLOBAL BLOCS
  // ============================================================

  sl.registerLazySingleton<AuthLoginBloc>(
    () => AuthLoginBloc(sl<AuthService>()),
  );

  sl.registerLazySingleton<MetadataBloc>(
    () => MetadataBloc(repository: sl<MetadataRepository>()),
  );

  sl.registerLazySingleton<CatalogBloc>(
    () => CatalogBloc(sl<CatalogRepository>()),
  );

  sl.registerFactory<AppBootstrapBloc>(
    () => AppBootstrapBloc(
      service: sl<CatalogRepositoryImpl>(),
      cache: sl<BootstrapCacheService>(),
    ),
  );

  // Register CatalogBloc only after its actual dependency is registered.
  // See the explanation below.
}
