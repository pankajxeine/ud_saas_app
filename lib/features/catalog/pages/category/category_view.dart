import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/retry_page_state.dart';
import 'package:ud_sass_app/core/widgets/components/search_empty_state.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';
import 'package:ud_sass_app/features/catalog/models/catalog_module.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';

class CategoryViewPage extends StatefulWidget {
  const CategoryViewPage({super.key, required this.categoryId});
  final String categoryId;
  @override
  State<CategoryViewPage> createState() => _CategoryViewPageState();
}

class _CategoryViewPageState extends State<CategoryViewPage> {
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
        final modules = state.modules;

        final filteredModules = modules.where((module) {
          final query = _searchQuery.toLowerCase();

          return module.name.toLowerCase().contains(query) ||
              module.moduleCode.toLowerCase().contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // _buildHeader(context),

            // _buildToolbar(context),
            if (state.loading && modules.isNotEmpty) const Loading(),
            Expanded(child: _buildContent(context, state, filteredModules)),
          ],
        );
      },
    );
  }
  // ---------------------------------------------------------------------------
  // Content states
  // ---------------------------------------------------------------------------

  Widget _buildContent(BuildContext context, CatalogState state, List modules) {
    if (state.loading && state.modules.isEmpty) {
      return const Center(child: Loading());
    }

    if (state.error != null && state.modules.isEmpty) {
      return RetryPageState(
        icon: Icons.error_outline,
        title: 'Unable to load Modules',
        message: state.error!,
        action: FilledButton.icon(
          onPressed: () {
            context.read<CatalogBloc>().add(LoadModules());
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    final activeModules = state.modules.where((app) => app.isActive).toList();

    final inactiveModules = state.modules
        .where((app) => !app.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_searchQuery.isNotEmpty && modules.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SearchEmptyState(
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
          child: EntityListPage<CatalogModule>(
            title: 'Modules',
            description: 'Explore and manage catalog modules',

            items: state.modules,

            titleBuilder: (module) => module.name,

            subtitleBuilder: (module) => module.description ?? '',

            iconBuilder: (module) => Icons.apps_outlined,

            statusBuilder: (module) =>
                module.isActive ? EntityStatus.active : EntityStatus.inactive,
            // metadataBuilder: (module) => [
            //   EntityMetadata(
            //     label: '${app.catalogModuleCategory.length} Categories',
            //     icon: Icons.category_outlined,
            //     color: Colors.blue,
            //   ),
            //   EntityMetadata(
            //     label: '${app.catalogModule.length} Modules',
            //     icon: Icons.widgets_outlined,
            //     color: Colors.green,
            //   ),
            // ],
            stats: [
              EntityStat(
                label: 'Total Modules',
                value: state.modules.length.toString(),
                icon: Icons.apps_rounded,
                color: Colors.blue,
              ),
              EntityStat(
                label: 'Active',
                value: activeModules.length.toString(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              EntityStat(
                label: 'Inactive',
                value: inactiveModules.length.toString(),
                icon: Icons.pause_circle_outline,
                color: Colors.orange,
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
              context.go('/catalog-modules/${app.moduleId}');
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
