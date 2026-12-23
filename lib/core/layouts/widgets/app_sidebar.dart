import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bootstrap/bloc/bootstrap_bloc.dart';
import '../../../bootstrap/bloc/bootstrap_event.dart';
import '../../../bootstrap/bloc/bootstrap_state.dart';
import '../../../features/catalog/models/catalog_application.dart';
import '../../../features/catalog/bloc/catalog_bloc.dart';
import '../../../features/catalog/bloc/catalog_event.dart' as catalog_events;

import '../../widgets/common/responsive_dropdown.dart';
import '../../widgets/components/page_state_view.dart';
import '../../theme/app_theme.dart';
import '../../navigation/app_route_definition.dart';
import '../../navigation/app_route_registry.dart';

IconData _iconFromRoute(int codePoint) {
  // ignore: non_const_argument_for_const_parameter
  return IconData(codePoint, fontFamily: 'MaterialIcons');
}

class AppNavDrawer extends StatelessWidget {
  const AppNavDrawer({super.key, this.routes = const []});

  final List<AppRouteDefinition> routes;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: AppSidebar(
          routesList: routes,
          currentRoute: GoRouterState.of(context).uri.path,
          onNavigate: (_) => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    this.routesList = const [],
    this.collapsed = false,
    this.currentRoute = '/',
    this.onNavigate,
    this.onToggle,
    this.footer,
    this.logo,
    this.appName = 'UD Workspace',
    this.workspaceName = 'My Workspace',
  });

  final bool collapsed;
  final String currentRoute;
  final ValueChanged<String>? onNavigate;
  final VoidCallback? onToggle;
  final List<AppRouteDefinition> routesList;
  final Widget? footer;
  final Widget? logo;
  final String appName;
  final String workspaceName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shellColors = AppTheme.shellColorScheme(theme.brightness);
    final routes = AppRouteRegistry.sidebarRoutes(routesList)
        .where(
          (route) => !route.path.split('/').any((part) => part.startsWith(':')),
        )
        .toList();
    final groupedRoutes = _groupRoutes(routes);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: collapsed ? 76 : 258,
      decoration: BoxDecoration(
        color: shellColors.surface,
        border: Border(right: BorderSide(color: shellColors.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = collapsed || constraints.maxWidth < 220;

          return Column(
            children: [
              _buildHeader(context, compact),
              const SizedBox(height: 12),
              if (!compact) _buildWorkspace(context),
              Expanded(
                child: routes.isEmpty
                    ? _buildEmptyState(context, compact)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                        children: [
                          for (final entry in groupedRoutes.entries) ...[
                            if (!compact &&
                                entry.key != null &&
                                entry.key!.isNotEmpty)
                              _buildSectionTitle(context, entry.key!),
                            for (final route in entry.value)
                              _buildRouteItem(context, route, compact: compact),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
              ),
              if (footer != null)
                _buildCustomFooter()
              else
                _buildDefaultFooter(context, compact: compact),
            ],
          );
        },
      ),
    );
  }

  Map<String?, List<AppRouteDefinition>> _groupRoutes(
    List<AppRouteDefinition> routes,
  ) {
    final grouped = <String?, List<AppRouteDefinition>>{};

    for (final route in routes) {
      grouped.putIfAbsent(route.section, () => []);
      grouped[route.section]!.add(route);
    }

    return grouped;
  }

  Widget _buildHeader(BuildContext context, bool compact) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shellColors = AppTheme.shellColorScheme(theme.brightness);

    return SizedBox(
      height: 70,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
        child: Row(
          children: [
            SizedBox(
              height: compact ? 28 : 40,
              width: compact ? 28 : 40,
              child:
                  logo ??
                  Container(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.layers_rounded,
                      color: colors.onPrimary,
                      size: compact ? 18 : 23,
                    ),
                  ),
            ),
            if (!compact) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: shellColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
            if (onToggle != null)
              IconButton(
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tightFor(
                  width: compact ? 28 : 40,
                  height: 40,
                ),
                onPressed: onToggle,
                tooltip: compact ? 'Expand sidebar' : 'Collapse sidebar',
                icon: Icon(
                  compact ? Icons.menu_rounded : Icons.menu_open_rounded,
                  size: compact ? 18 : 21,
                  color: shellColors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspace(BuildContext context) {
    AppBootstrapBloc? bootstrapBloc;
    try {
      bootstrapBloc = context.read<AppBootstrapBloc>();
    } catch (_) {
      // The sidebar is also used in isolated widget tests without providers.
    }
    if (bootstrapBloc == null) return _buildWorkspaceFallback(context);

    return BlocBuilder<AppBootstrapBloc, AppBootstrapState>(
      builder: (context, state) {
        if (state.applications.isEmpty && !state.isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.read<AppBootstrapBloc>().add(
                const AppBootstrapRequested(),
              );
            }
          });
        }

        return _buildApplicationWorkspace(context, state);
      },
    );
  }

  Widget _buildApplicationWorkspace(
    BuildContext context,
    AppBootstrapState state,
  ) {
    final theme = Theme.of(context);
    final colors = AppTheme.shellColorScheme(theme.brightness);
    final selectedId = state.selectedApplicationId;
    CatalogApplication? selectedApplication;
    for (final application in state.applications) {
      if (application.applicationId == selectedId) {
        selectedApplication = application;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.business_outlined,
                  color: colors.onSurfaceVariant,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ResponsiveDropdown<String>(
                  title: 'Select application',
                  hintText: state.isLoadingApplications
                      ? 'Loading applications...'
                      : 'Select application',
                  subtitle: selectedApplication?.description,
                  value: selectedId,
                  showWorkspaceStyle: false,
                  items: [
                    for (final application in state.applications)
                      DropdownMenuItem<String>(
                        value: application.applicationId,
                        child: _applicationOption(application, colors),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null) {
                      context.read<AppBootstrapBloc>().add(
                        ApplicationSelected(id),
                      );
                      // Reset catalog-page state as well. Its lists are
                      // application-scoped and must not display the previous
                      // application's categories or modules.
                      try {
                        context.read<CatalogBloc>().add(
                          catalog_events.SelectApplication(id),
                        );
                      } catch (_) {
                        // Some isolated sidebar previews do not provide the
                        // catalog BLoC; bootstrap still owns the selection.
                      }
                    }
                  },
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  foregroundColor: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _applicationOption(
    CatalogApplication application,
    ColorScheme colors,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          application.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        if (application.description != null &&
            application.description!.trim().isNotEmpty)
          Text(
            application.description!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
          ),
      ],
    );
  }

  Widget _buildWorkspaceFallback(BuildContext context) {
    final colors = AppTheme.shellColorScheme(Theme.of(context).brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.business_outlined,
                color: colors.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(workspaceName, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final colors = AppTheme.shellColorScheme(Theme.of(context).brightness);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildRouteItem(
    BuildContext context,
    AppRouteDefinition route, {
    required bool compact,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shellColors = AppTheme.shellColorScheme(theme.brightness);
    final selected = AppRouteRegistry.isActive(route, currentRoute);
    final label = route.label ?? route.name;
    final activeIcon = _iconFromRoute(
      selected ? route.selectedIcon : route.icon,
    );

    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Tooltip(
          message: label,
          child: Material(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _navigate(context, route),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Semantics(
                    label: label,
                    selected: selected,
                    button: true,
                    child: Icon(
                      activeIcon,
                      color: selected
                          ? colors.onPrimary
                          : shellColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _navigate(context, route),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 12),
                Icon(
                  activeIcon,
                  size: 20,
                  color: selected
                      ? colors.onPrimary
                      : shellColors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? colors.onPrimary
                          : shellColors.onSurface,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 3,
                    height: 22,
                    decoration: BoxDecoration(
                      color: colors.onPrimary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool compact) {
    if (compact) return const SizedBox.shrink();

    return const PageStateView(
      type: PageStateType.empty,
      icon: Icons.menu_open_rounded,
      title: 'No navigation items',
      message: 'No navigation items are available.',
      iconSize: 28,
      showIcon: true,
    );
  }

  Widget _buildDefaultFooter(BuildContext context, {required bool compact}) {
    final colors = AppTheme.shellColorScheme(Theme.of(context).brightness);

    return Column(
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: compact
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.surfaceContainerHighest,
                child: Text(
                  'UD',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'Workspace admin',
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_horiz_rounded, color: colors.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomFooter() {
    return Column(
      children: [
        const Divider(height: 1),
        Padding(padding: const EdgeInsets.all(12), child: footer!),
      ],
    );
  }

  void _navigate(BuildContext context, AppRouteDefinition route) {
    onNavigate?.call(route.path);
    context.go(route.path);
  }
}
