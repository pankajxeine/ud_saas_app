import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ud_sass_app/auth/core/bloc/auth_bloc.dart';
import 'package:ud_sass_app/auth/core/data/auth_session_manager.dart';
import 'package:ud_sass_app/core/api/rest_api.dart';

// Import your actual AuthSessionManager file.

import 'package:ud_sass_app/core/config/app_logger.dart';
import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/config/local_storage.dart';

import 'package:ud_sass_app/core/layouts/bloc/layout/layout_cubit.dart';
import 'package:ud_sass_app/core/layouts/bloc/navigation/navigation_cubit.dart';
import 'package:ud_sass_app/core/theme/bloc/theme_cubit.dart';
import 'package:ud_sass_app/di/injection.dart';

import 'features/catalog/bloc/catalog_bloc.dart';
import 'bootstrap/bloc/bootstrap_bloc.dart';
import 'bootstrap/bloc/bootstrap_event.dart';
import 'metadata_designer/bloc/metadata_bloc.dart';

import 'app.dart';
import 'core/theme/theme_utils.dart';

const bool enableWebSemantics = bool.fromEnvironment(
  'ENABLE_WEB_SEMANTICS',
  defaultValue: false,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ------------------------------------------------------------
  // Logger
  // ------------------------------------------------------------
  AppLogger.configure(isProduction: false);

  final log = AppLogger.getLogger('main_local.dart');

  log.info('Application startup started');

  // ------------------------------------------------------------
  // Environment
  // ------------------------------------------------------------
  ProfileConstants.setEnvironment(Environment.dev);

  log.info('Environment configured: {}', [Environment.dev.name]);

  // ------------------------------------------------------------
  // Web Semantics
  // ------------------------------------------------------------
  if (kIsWeb && enableWebSemantics) {
    SemanticsBinding.instance.ensureSemantics();
    log.debug('Web semantics enabled');
  }

  // ------------------------------------------------------------
  // Dependency Injection
  // ------------------------------------------------------------
  await configureDependencies();

  log.info('Dependency injection initialized');

  // ------------------------------------------------------------
  // Local Storage
  // ------------------------------------------------------------
  AppLocalStorage().setStorage(StorageType.sharedPreferences);

  log.info('Local storage initialized');

  const defaultLanguage = 'en';

  await AppLocalStorage().save(StorageKeys.language.name, defaultLanguage);

  // ------------------------------------------------------------
  // CRM Resource API
  // ------------------------------------------------------------
  // AuthSessionManager must already be registered in GetIt.
  // This provider is called before every RestApi request.
  RestApi.configureGlobal(
    baseUrl: ProfileConstants.api.toString(),
    accessTokenProvider: () async {
      try {
        final sessionManager = sl<AuthSessionManager>();

        final session = await sessionManager.restoreSession();
        final token = session?.accessToken;

        log.debug(
          'CRM access token provider: session available={}, token available={}',
          [session != null, token != null && token.trim().isNotEmpty],
        );

        return token;
      } catch (error, stack) {
        log.error(
          'Failed to retrieve CRM access token from AuthSessionManager',
          [error, stack],
        );

        return null;
      }
    },
  );

  log.info('CRM RestApi configured: {}', [ProfileConstants.api.toString()]);

  // ------------------------------------------------------------
  // Theme Settings
  // ------------------------------------------------------------
  final SharedPreferences prefs = sl<SharedPreferences>();

  final settings = await loadSettings(prefs);

  log.info('Theme settings loaded');

  // ------------------------------------------------------------
  // Global BLoC Providers
  // ------------------------------------------------------------
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) =>
              ThemeCubit(initialSettings: settings, preferences: prefs),
        ),

        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),

        BlocProvider<CatalogBloc>.value(value: sl<CatalogBloc>()),

        BlocProvider<AppBootstrapBloc>(
          create: (_) =>
              sl<AppBootstrapBloc>()..add(const AppBootstrapRequested()),
        ),

        BlocProvider<MetadataBloc>.value(value: sl<MetadataBloc>()),

        BlocProvider<NavigationCubit>.value(value: sl<NavigationCubit>()),

        BlocProvider<LayoutCubit>.value(value: sl<LayoutCubit>()),
      ],
      child: const _DeferredFirstFrameApp(child: AppRoot()),
    ),
  );

  log.info('Application runApp completed');
}

// --------------------------------------------------------------
// Deferred First Frame
// --------------------------------------------------------------

class _DeferredFirstFrameApp extends StatefulWidget {
  const _DeferredFirstFrameApp({required this.child});

  final Widget child;

  @override
  State<_DeferredFirstFrameApp> createState() => _DeferredFirstFrameAppState();
}

class _DeferredFirstFrameAppState extends State<_DeferredFirstFrameApp> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      setState(() {
        _ready = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _ready ? widget.child : const SizedBox.shrink();
  }
}

String getReleaseTagName() => 'Release';
