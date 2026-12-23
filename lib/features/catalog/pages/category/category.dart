import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import 'package:ud_sass_app/core/widgets/components/search_empty_state.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';
import 'package:ud_sass_app/features/catalog/models/catalog_category.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import 'config/catalog_category_form_meta.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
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
        final categories = state.categories;

        final filteredCategories = categories.where((category) {
          final query = _searchQuery.toLowerCase();

          return category.name.toLowerCase().contains(query) ||
              category.categoryCode.toLowerCase().contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // _buildHeader(context),

            // _buildToolbar(context),
            if (state.loading && categories.isNotEmpty) const Loading(),
            Expanded(child: _buildContent(context, state, filteredCategories)),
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
    List categories,
  ) {
    if (state.loading && state.modules.isEmpty) {
      return const Center(child: Loading());
    }

    if (state.error != null && state.modules.isEmpty) {
      return PageStateView(
        icon: Icons.error_outline,
        title: 'Unable to load application category',
        message: state.error!,
        action: FilledButton.icon(
          onPressed: () {
            context.read<CatalogBloc>().add(LoadCategories());
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    final activeCategory = state.categories
        .where((app) => app.isActive)
        .toList();

    final inactiveCategory = state.categories
        .where((app) => !app.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_searchQuery.isNotEmpty && categories.isEmpty)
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
          child: EntityListPage<CatalogModuleCategory>(
            title: 'Category',
            description: 'Explore and manage catalog category',
            formMeta: categoryFormMeta,
            items: state.categories,

            titleBuilder: (category) => category.name,

            subtitleBuilder: (category) => category.description ?? '',

            iconBuilder: (category) => Icons.apps_outlined,

            statusBuilder: (category) =>
                category.isActive ? EntityStatus.active : EntityStatus.inactive,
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
                label: 'Total Category',
                value: state.categories.length.toString(),
                icon: Icons.apps_rounded,
                color: Colors.blue,
              ),
              EntityStat(
                label: 'Active',
                value: activeCategory.length.toString(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              EntityStat(
                label: 'Inactive',
                value: inactiveCategory.length.toString(),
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

            onCreateSubmit: (data) async {
              context.read<CatalogBloc>().add(SaveCategory(data));
            },
            onCreate: () {
              // Open create application page
            },

            onTap: (app) {
              print("category Id: $app.categoryId ");
              context.go('/catalog-category/${app.categoryId}');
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
