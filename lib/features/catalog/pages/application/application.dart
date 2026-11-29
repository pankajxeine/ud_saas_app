import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import '../../models/catalog_application.dart';

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        final applications = state.applications;

        final filteredApplications = applications.where((application) {
          final query = _searchQuery.toLowerCase();

          return application.name.toLowerCase().contains(query) ||
              application.applicationCode.toLowerCase().contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // _buildHeader(context),

            // _buildToolbar(context),
            if (state.loading && applications.isNotEmpty)
              const LinearProgressIndicator(),
            Expanded(
              child: _buildContent(context, state, filteredApplications),
            ),
          ],
        );
      },
    );
  }
  // ---------------------------------------------------------------------------
  // Content states
  // ---------------------------------------------------------------------------

  Widget _buildContent(
    BuildContext context,
    CatalogState state,
    List applications,
  ) {
    if (state.loading && state.applications.isEmpty) {
      return const Center(child: Loading());
    }

    if (state.error != null && state.applications.isEmpty) {
      return _MessageState(
        icon: Icons.error_outline,
        title: 'Unable to load applications',
        message: state.error!,
        action: FilledButton.icon(
          onPressed: () {
            context.read<CatalogBloc>().add(LoadApplications());
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    final activeApplications = state.applications
        .where((app) => app.isActive)
        .toList();

    final inactiveApplications = state.applications
        .where((app) => !app.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_searchQuery.isNotEmpty && applications.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: _SearchEmptyState(
              query: _searchQuery,
              onClear: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
            ),
          ),

        Expanded(
          child: EntityListPage<CatalogApplication>(
            title: 'Applications',
            description: 'Explore and manage catalog applications',

            items: state.applications,

            titleBuilder: (app) => app.name,

            subtitleBuilder: (app) => app.description ?? '',

            iconBuilder: (app) => Icons.apps_outlined,

            statusBuilder: (app) =>
                app.isActive ? EntityStatus.active : EntityStatus.inactive,
            metadataBuilder: (app) => [
              EntityMetadata(
                label: '${app.catalogModuleCategory.length} Categories',
                icon: Icons.category_outlined,
                color: Colors.blue,
              ),
              EntityMetadata(
                label: '${app.catalogModule.length} Modules',
                icon: Icons.widgets_outlined,
                color: Colors.green,
              ),
            ],
            stats: [
              EntityStat(
                label: 'Total Applications',
                value: state.applications.length.toString(),
                icon: Icons.apps_rounded,
                color: Colors.blue,
              ),
              EntityStat(
                label: 'Active',
                value: activeApplications.length.toString(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              EntityStat(
                label: 'Inactive',
                value: inactiveApplications.length.toString(),
                icon: Icons.pause_circle_outline,
                color: Colors.orange,
              ),
              EntityStat(
                label: 'Categories',
                value: state.categories.length.toString(),
                icon: Icons.layers_outlined,
                color: Colors.purple,
              ),
            ],

            // extraFilters: ApplicationFilters(
            //   categories: state.categories
            //       .map((category) => category.name)
            //       .toList(),

            //   modules: state.modules.map((module) => module.name).toList(),

            //   // selectedCategory: state.selectedCategory,
            //   // selectedModule: state.selectedModule,
            //   onCategoryChanged: (value) {
            //     context.read<CatalogBloc>().add(
            //       FilterApplicationByCategory(value),
            //     );
            //   },

            //   onModuleChanged: (value) {
            //     context.read<CatalogBloc>().add(FilterApplicationByModule(value));
            //   },
            // ),

            // appliedFilterCount: state.activeFilterCount,
            onClearFilters: () {
              context.read<CatalogBloc>().add(ClearApplicationFilters());
            },

            onCreate: () {
              // Open create application page
            },

            onTap: (app) {
              print("app;ication Id: app.applicationId ");
              context.go('/applications/${app.applicationId}');
            },

            onEdit: (app) {
              // Open edit application
            },

            onDelete: (app) {
              // Delete application
            },

            showStatistics: true,
            showSearch: true,
            showStatusFilter: true,
            showGrid: true,
            showPagination: true,

            pageSize: 8,
            maxGridColumns: 4,
            gridItemHeight: 110,
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.warning_amber_outlined),
          title: const Text('Delete application?'),
          content: const Text(
            'Are you sure you want to delete this application? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () {
                context.read<CatalogBloc>().add(DeleteApplication(id));
                Navigator.pop(dialogContext);
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  final String query;
  final VoidCallback onClear;

  const _SearchEmptyState({required this.query, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.search_off, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'No applications found for "$query".',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        TextButton(onPressed: onClear, child: const Text('Clear search')),
      ],
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
