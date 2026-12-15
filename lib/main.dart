import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_bloc.dart';

import 'package:ud_sass_app/core/config/app_logger.dart';
import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/config/local_storage.dart';
import 'package:ud_sass_app/core/layouts/bloc/layout/layout_cubit.dart';
import 'package:ud_sass_app/core/layouts/bloc/navigation/navigation_cubit.dart';

import 'package:ud_sass_app/core/theme/bloc/theme_cubit.dart';

import 'package:ud_sass_app/di/injection.dart';

// Authentication

// Catalog
import 'features/catalog/bloc/catalog_bloc.dart';
import 'bootstrap/bloc/bootstrap_bloc.dart';
import 'bootstrap/bloc/bootstrap_event.dart';

// Metadata
import 'metadata_designer/bloc/metadata_bloc.dart';

// Metadata Reference - include only if separate
// import 'features/metadata_reference/bloc/metadata_reference_bloc.dart';

import 'app.dart';
import 'core/theme/theme_utils.dart';
// import 'web_bridge.dart';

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

  // ------------------------------------------------------------
  // Environment
  // ------------------------------------------------------------
  ProfileConstants.setEnvironment(Environment.dev);

  log.info('Starting App with env: {}', [Environment.dev.name]);

  // ------------------------------------------------------------
  // Web Semantics
  // ------------------------------------------------------------
  if (kIsWeb && enableWebSemantics) {
    SemanticsBinding.instance.ensureSemantics();
  }

  // ------------------------------------------------------------
  // Dependency Injection
  // ------------------------------------------------------------
  await configureDependencies();

  // ------------------------------------------------------------
  // Local Storage
  // ------------------------------------------------------------
  AppLocalStorage().setStorage(StorageType.sharedPreferences);

  const defaultLanguage = 'en';

  await AppLocalStorage().save(StorageKeys.language.name, defaultLanguage);

  // ------------------------------------------------------------
  // Theme Settings
  // ------------------------------------------------------------
  final SharedPreferences prefs = sl<SharedPreferences>();

  final settings = await loadSettings(prefs);

  // ------------------------------------------------------------
  // Global BLoC Providers
  // ------------------------------------------------------------
  runApp(
    MultiBlocProvider(
      providers: [
        // Theme
        BlocProvider<ThemeCubit>(
          create: (_) =>
              ThemeCubit(initialSettings: settings, preferences: prefs),
        ),

        // Authentication
        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),

        // Catalog
        BlocProvider<CatalogBloc>.value(value: sl<CatalogBloc>()),

        BlocProvider<AppBootstrapBloc>(
          create: (_) =>
              sl<AppBootstrapBloc>()..add(const AppBootstrapRequested()),
        ),

        // Metadata
        BlocProvider<MetadataBloc>.value(value: sl<MetadataBloc>()),

        // Navigation
        BlocProvider<NavigationCubit>.value(value: sl<NavigationCubit>()),

        // Layout
        BlocProvider<LayoutCubit>.value(value: sl<LayoutCubit>()),
      ],
      child: const _DeferredFirstFrameApp(child: AppRoot()),
    ),
  );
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
