import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_bloc.dart';
import 'package:ud_sass_app/auth/core/config/auth_config.dart';
import 'package:ud_sass_app/auth/core/contracts/auth_repository.dart';
import 'package:ud_sass_app/auth/core/contracts/browser_adapter.dart';
import 'package:ud_sass_app/auth/core/contracts/interactive_auth_repository.dart';
import 'package:ud_sass_app/auth/core/contracts/oauth_transaction_store.dart';
import 'package:ud_sass_app/auth/core/contracts/token_storage.dart';
import 'package:ud_sass_app/auth/core/data/auth_flow_service.dart';
import 'package:ud_sass_app/auth/core/data/auth_session_manager.dart';
import 'package:ud_sass_app/auth/core/data/fastify_interaction_auth_repository.dart';
import 'package:ud_sass_app/auth/core/data/oauth_auth_repository.dart';
import 'package:ud_sass_app/auth/core/platform/app_links_callback_adapter.dart';
import 'package:ud_sass_app/auth/core/security/jwks_oidc_token_validator.dart';
import 'package:ud_sass_app/auth/core/security/oidc_token_validator.dart';
import 'package:ud_sass_app/auth/core/security/access_token_validator.dart';
import 'package:ud_sass_app/auth/core/storage/secure_token_storage.dart';
import 'package:ud_sass_app/auth/core/storage/web_token_storage.dart';
import 'package:ud_sass_app/auth/core/storage/web_oauth_transaction_store.dart';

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
// import 'package:ud_sass_app/features/auth/service/auth_service.dart';
// import 'package:ud_sass_app/features/auth/bloc/auth_login_bloc.dart';
import 'package:ud_sass_app/tenant/repository/tenant_config_repository.dart';

// Catalog
import 'package:ud_sass_app/features/catalog/bloc/catalog_bloc.dart';
import 'package:ud_sass_app/features/catalog/repository/catalog_repository.dart';
import 'package:ud_sass_app/features/catalog/services/catalog_service.dart';
import 'package:ud_sass_app/auth/core/platform/web_callback_adapter.dart';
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
  // AUTHENTICATION
  // ============================================================

  // HTTP client
  sl.registerLazySingleton<Dio>(() => Dio());

  sl.registerLazySingleton<AuthConfig>(
    () => AuthConfig(
      issuer: ProfileConstants.authIssuer,
      clientId: ProfileConstants.authClientId,
      redirectUri: ProfileConstants.authRedirectUri,
      apiAudience: ProfileConstants.authApiAudience,
    ),
  );

  // Register concrete implementations of these interfaces.
  // Replace the class names below with your actual implementation names.

  sl.registerLazySingleton<BrowserAuthAdapter>(
    () => kIsWeb ? WebRedirectAuthAdapter() : AppLinksCallbackAdapter(),
  );

  sl.registerLazySingleton<TokenStorage>(() {
    if (kIsWeb) {
      return WebTokenStorage();
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
        return SecureTokenStorage();

      case TargetPlatform.fuchsia:
        return SecureTokenStorage();
    }
  });

  sl.registerLazySingleton<OAuthTransactionStore>(
    () => WebSessionOAuthTransactionStore(),
  );

  // ID token validator
  sl.registerLazySingleton<OidcTokenValidator>(
    () => JwksOidcTokenValidator(jwksUri: sl<AuthConfig>().jwksUri),
  );

  // Access token validator
  sl.registerLazySingleton<AccessTokenValidator>(
    () => AccessTokenValidator(
      jwksUri: sl<AuthConfig>().jwksUri,
      issuer: sl<AuthConfig>().issuer,
      expectedAudience: sl<AuthConfig>().apiAudience,
      clockSkew: sl<AuthConfig>().clockSkew,
    ),
  );

  sl.registerLazySingleton<AuthSessionManager>(
    () => AuthSessionManager(
      config: sl<AuthConfig>(),
      dio: sl<Dio>(),
      storage: sl<TokenStorage>(),
    ),
  );
  sl.registerLazySingleton<AuthFlowService>(
    () => AuthFlowService(
      config: sl<AuthConfig>(),
      dio: sl<Dio>(),
      browser: sl<BrowserAuthAdapter>(),
      transactions: sl<OAuthTransactionStore>(),
      validator: sl<OidcTokenValidator>(),
      accessTokenValidator: sl<AccessTokenValidator>(),
      sessionManager: sl<AuthSessionManager>(),
      interactionStartPath: '/auth/interactions',
      credentialsPathTemplate: '/auth/interactions/{interactionId}/credentials',
      mfaPathTemplate: '/auth/interactions/{interactionId}/mfa',
    ),
  );
  // Concrete repository
  sl.registerLazySingleton<FastifyInteractionAuthRepository>(
    () => FastifyInteractionAuthRepository(
      config: sl<AuthConfig>(),
      browser: sl<BrowserAuthAdapter>(),
      storage: sl<TokenStorage>(),
      transactionStore: sl<OAuthTransactionStore>(),
      sessionManager: sl<AuthSessionManager>(),
      authFlow: sl<AuthFlowService>(),
    ),
  );

  sl.registerLazySingleton<OAuthAuthRepository>(
    () => OAuthAuthRepository(
      config: sl<AuthConfig>(),
      browser: sl<BrowserAuthAdapter>(),
      storage: sl<TokenStorage>(),
      transactionStore: sl<OAuthTransactionStore>(),
      sessionManager: sl<AuthSessionManager>(),
      authFlow: sl<AuthFlowService>(),
    ),
  );

  // Register both interfaces using the SAME repository instance.
  sl.registerLazySingleton<InteractiveAuthRepository>(
    () => sl<FastifyInteractionAuthRepository>(),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => sl<FastifyInteractionAuthRepository>(),
  );

  // ============================================================
  // SERVICES
  // ============================================================
  // sl.registerLazySingleton<AuthService>(
  //   () => AuthService(
  //     baseUrl: ProfileConstants.api.toString(),
  //     authIssuer: ProfileConstants.authIssuer,
  //     tenantConfigRepository: sl<TenantConfigRepository>(),
  //   ),
  // );

  sl.registerLazySingleton<TenantConfigRepository>(
    () => TenantConfigRepository(
      authBaseUrl: ProfileConstants.authIssuer,
      cache: sl<LocalCacheService>(),
    ),
  );

  // ============================================================
  // REPOSITORIES
  // ============================================================

  // sl.registerLazySingleton<RestApi>(
  //   () => RestApi(baseUrl: ProfileConstants.api.toString()),
  // );
  sl.registerLazySingleton<RestApi>(
    () => RestApi(
      baseUrl: ProfileConstants.api.toString(),
      accessTokenProvider: () async {
        final session = await sl<AuthSessionManager>().restoreSession();
        return session?.accessToken;
      },
    ),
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
  sl.registerLazySingleton<CatalogRepository>(
    () => sl<CatalogRepositoryImpl>(),
  );

  // ============================================================
  // GLOBAL CUBITS
  // ============================================================

  sl.registerLazySingleton<NavigationCubit>(() => NavigationCubit());

  sl.registerLazySingleton<LayoutCubit>(() => LayoutCubit());

  // ThemeCubit is initialized separately in main.dart.

  // ============================================================
  // GLOBAL BLOCS
  // ============================================================

  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl<AuthRepository>()));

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

  RestApi.configureGlobal(
    baseUrl: ProfileConstants.api.toString(),
    accessTokenProvider: () async {
      final sessionManager = sl<AuthSessionManager>();
      final session = await sessionManager.restoreSession();

      return session?.accessToken;
    },
  );
}
