import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/theme/app_theme.dart';
import 'package:ud_sass_app/core/theme/bloc/theme_cubit.dart';

import '../navigation/app_route_definition.dart';
import '../navigation/app_route_registry.dart';

import 'layout/app_layout_config.dart';
import 'bloc/layout/layout_cubit.dart';
import 'bloc/layout/layout_state.dart';
import 'layout/layout_scope.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/app_bar.dart';
import 'widgets/app_breadcrumb.dart';
import 'widgets/app_navigation.dart';
import 'app_scaffold.dart';
import '../widgets/components/app_shell_panel_scope.dart';

class AppLayout extends StatefulWidget {
  const AppLayout({
    super.key,
    required this.body,
    this.routesList = const [],
    this.config = const AppLayoutConfig(),
  });

  final Widget body;
  final List<AppRouteDefinition> routesList;
  final AppLayoutConfig config;

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AppShellPanelController _shellPanelController =
      AppShellPanelController();

  double? _lastWidth;

  @override
  void dispose() {
    _shellPanelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LayoutCubit(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _updateLayoutSize(context, constraints.maxWidth);

          return BlocBuilder<LayoutCubit, LayoutState>(
            builder: (context, state) {
              final sizeClass = constraints.maxWidth < kTabletBreakpoint
                  ? SizeClass.mobile
                  : constraints.maxWidth < kDesktopBreakpoint
                  ? SizeClass.tablet
                  : SizeClass.desktop;
              final isMobile = sizeClass == SizeClass.mobile;
              final isTablet = sizeClass == SizeClass.tablet;

              final breakpoint = switch (sizeClass) {
                SizeClass.mobile => LayoutBreakpoint.mobile,
                SizeClass.tablet => LayoutBreakpoint.tablet,
                SizeClass.desktop => LayoutBreakpoint.desktop,
              };

              return MainLayoutScope(
                breakpoint: breakpoint,
                openDrawer: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                child: AppShellPanelScope(
                  controller: _shellPanelController,
                  child: _AppShell(
                    scaffoldKey: _scaffoldKey,
                    body: widget.body,
                    routesList: widget.routesList,
                    config: widget.config,
                    isMobile: isMobile,
                    isTablet: isTablet,
                    collapsed: state.collapsed,
                    onToggleSidebar: context.read<LayoutCubit>().toggleCollapse,
                    shellPanelController: _shellPanelController,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _updateLayoutSize(BuildContext context, double width) {
    if (_lastWidth == width) return;

    _lastWidth = width;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<LayoutCubit>().updateSize(
        width,
        sm: kTabletBreakpoint,
        lg: kDesktopBreakpoint,
      );
    });
  }
}

// =============================================================================
// App Shell
// =============================================================================

class _AppShell extends StatelessWidget {
  const _AppShell({
    required this.scaffoldKey,
    required this.body,
    required this.routesList,
    required this.config,
    required this.isMobile,
    required this.isTablet,
    required this.collapsed,
    required this.onToggleSidebar,
    required this.shellPanelController,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final Widget body;
  final List<AppRouteDefinition> routesList;
  final AppLayoutConfig config;

  final bool isMobile;
  final bool isTablet;
  final bool collapsed;
  final VoidCallback onToggleSidebar;
  final AppShellPanelController shellPanelController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shellColors = AppTheme.shellColorScheme(theme.brightness);
    final effectiveConfig =
        context.watch<ThemeCubit>().state.settings.layoutConfig ?? config;

    final routeState = GoRouterState.of(context);
    final currentRoute = routeState.uri.path;
    final breadcrumbRoutes = AppRouteRegistry.breadcrumbs(
      routesList,
      currentRoute,
    );
    final breadcrumbs = breadcrumbRoutes
        .map((route) => route.label ?? route.name)
        .toList();
    final currentRouteDefinition = AppRouteRegistry.byPath(
      routesList,
      currentRoute,
    );
    final parentRouteName = currentRouteDefinition?.parentName;
    final parentRoute = parentRouteName == null
        ? null
        : AppRouteRegistry.byName(routesList, parentRouteName);
    final parentParameters = parentRoute == null
        ? const <String>{}
        : RegExp(r':([A-Za-z_][A-Za-z0-9_]*)')
              .allMatches(parentRoute.path)
              .map((match) => match.group(1)!)
              .toSet();
    final parentPath =
        parentRoute != null &&
            parentParameters.every(
              (parameter) => routeState.pathParameters.containsKey(parameter),
            )
        ? AppRouteRegistry.pathFor(
            routesList,
            parentRoute.name,
            parameters: routeState.pathParameters,
          )
        : null;
    AppRouteDefinition? dashboardRoute;
    for (final route in routesList) {
      if (route.enabled && route.path == '/dashboard') {
        dashboardRoute = route;
        break;
      }
    }
    final fallbackRoute = dashboardRoute;

    final router = GoRouter.of(context);
    final canGoBack =
        parentPath != null ||
        router.canPop() ||
        (fallbackRoute != null && currentRoute != fallbackRoute.path);
    final VoidCallback? onBack = canGoBack
        ? () {
            if (parentPath != null) {
              context.go(parentPath);
            } else if (router.canPop()) {
              context.pop();
            } else if (fallbackRoute != null) {
              context.go(fallbackRoute.path);
            }
          }
        : null;

    final isDesktop = !isMobile && !isTablet;

    final showSidebar = effectiveConfig.showSidebar && isDesktop;
    final showRail = effectiveConfig.showNavigationRail && isTablet;
    final showBottomBar = effectiveConfig.showBottomNavigation && isMobile;
    final contentGradient = effectiveConfig.useSurfaceGradient
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [shellColors.surfaceContainer, shellColors.surface],
          )
        : null;
    final contentBackground = BoxDecoration(
      color: effectiveConfig.useSurfaceGradient
          ? null
          : shellColors.surfaceContainer,
      gradient: contentGradient,
    );

    final appBar = effectiveConfig.showAppBar
        ? AppTopBar(
            isMobile: isMobile,
            collapsed: collapsed,
            onToggle: onToggleSidebar,
            backgroundDecoration: const BoxDecoration(
              color: Colors.transparent,
            ),
            breadcrumbs: isMobile ? const [] : breadcrumbs,
            onBack: isMobile ? null : onBack,
          )
        : null;

    final mobilePageHeader = isMobile && breadcrumbs.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    tooltip: 'Back',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                Expanded(
                  child: AppBreadcrumb(
                    currentRoute: currentRoute,
                    routes: routesList,
                  ),
                ),
              ],
            ),
          )
        : null;

    Widget buildSidebar() {
      if (!showRail && !showSidebar) {
        return const SizedBox.shrink();
      }

      return AppSidebar(
        routesList: routesList,
        collapsed: collapsed,
        currentRoute: currentRoute,
        onToggle: collapsed ? null : onToggleSidebar,
      );
    }

    // Main content surface with rounded top corners.
    Widget buildContentSurface(Widget child) {
      return Expanded(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppTheme.radiusLarge),
              topRight: Radius.circular(AppTheme.radiusLarge),
            ),
          ),
          // clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
    }

    final pageContent = Column(
      children: [?appBar, ?mobilePageHeader, buildContentSurface(body)],
    );

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildSidebar(),
        Expanded(
          child: Container(
            decoration: contentBackground,
            child: AnimatedBuilder(
              animation: shellPanelController,
              child: pageContent,
              builder: (context, pageContent) {
                final panel = shellPanelController.configuration;
                if (panel == null) return pageContent!;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: pageContent!),
                    ClipRect(
                      child: AnimatedBuilder(
                        animation: panel.animation,
                        builder: (context, child) {
                          return Align(
                            alignment: Alignment.centerRight,
                            widthFactor: panel.animation.value,
                            child: SizedBox(width: panel.width, child: child),
                          );
                        },
                        child: panel.panelBuilder(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );

    final backgroundDecoration = effectiveConfig.useBackgroundGradient
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [shellColors.surface, shellColors.surfaceContainerHigh],
            ),
          )
        : BoxDecoration(color: shellColors.surface);

    return AppScaffold(
      scaffoldKey: scaffoldKey,
      backgroundColor: shellColors.surface,
      drawer: Drawer(
        width: 280,
        child: AppSidebar(
          routesList: routesList,
          currentRoute: currentRoute,
          onNavigate: (_) => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: showBottomBar
          ? AppNavigation(
              currentRoute: currentRoute,
              routesList: routesList,
              type: AppNavigationType.bottomBar,
            )
          : null,
      body: DecoratedBox(
        decoration: backgroundDecoration,
        child: SafeArea(child: content),
      ),
    );
  }
}
