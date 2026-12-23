import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';
import 'package:ud_sass_app/core/widgets/components/status_badge.dart';
import 'package:ud_sass_app/core/widgets/components/overview_form.dart';
import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_content.dart';
import '../../widgets/modules_list.dart';
import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_state.dart';
import '../../bloc/catalog_event.dart';

import '../../models/catalog_module.dart';
import '../../models/catalog_category.dart';

import 'config/catalog_category_form_meta.dart';

class CategoryDetailPage extends StatelessWidget {
  final String? selectedCategoryId;

  const CategoryDetailPage({super.key, required this.selectedCategoryId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        if (state.loading) {
          return const Loading();
        }

        final category = state.selectedCategory;

        if (category == null) {
          return const PageStateView(
            type: PageStateType.empty,
            title: 'Category not found',
            message: 'The requested category could not be found.',
          );
        }
        return _CategoryWorkspace(
          key: ValueKey(category.categoryId),
          category: category,
          categories: state.categories,
        );
      },
    );
  }
}

// ============================================================
// Category Workspace
// ============================================================

class _CategoryWorkspace extends StatefulWidget {
  final CatalogModuleCategory category;
  final List<CatalogModuleCategory> categories;

  const _CategoryWorkspace({
    super.key,
    required this.category,
    required this.categories,
  });

  @override
  State<_CategoryWorkspace> createState() => _CategoryWorkspaceState();
}

class _CategoryWorkspaceState extends State<_CategoryWorkspace> {
  EntityMode _mode = EntityMode.view;

  void _changeMode(EntityMode mode) {
    setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: category.name,
            description: category.description,
            selectorItems: [
              for (final item in widget.categories)
                DropdownMenuItem<String>(
                  value: item.categoryId,
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selectedValue: category.categoryId,
            selectorTitle: 'Select category',
            selectorDescription: category.description,
            onSelectionChanged: (categoryId) {
              if (categoryId != null && categoryId != category.categoryId) {
                context.go('/catalog-category/$categoryId');
              }
            },
            leading: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.category_outlined,
                color: theme.colorScheme.primary,
                size: 42,
              ),
            ),
            status: AppStatusBadge(
              label: category.isActive ? 'Active' : 'Inactive',
              type: category.isActive
                  ? AppStatusType.active
                  : AppStatusType.inactive,
            ),
          ),

          const SizedBox(height: 20),

          _CategoryTabs(
            category: category,
            mode: _mode,
            onModeChanged: _changeMode,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Category Tabs
// ============================================================

class _CategoryTabs extends StatelessWidget {
  final CatalogModuleCategory category;
  final EntityMode mode;
  final ValueChanged<EntityMode> onModeChanged;

  const _CategoryTabs({
    required this.category,
    required this.mode,
    required this.onModeChanged,
  });

  static const _tabs = [
    _CategoryTabData(label: 'Overview', icon: Icons.dashboard_outlined),
    _CategoryTabData(label: 'Modules', icon: Icons.widgets_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: _tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorWeight: 3,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            tabs: _tabs.map((tab) {
              return Tab(
                height: 58,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tab.icon, size: 20),
                    const SizedBox(width: 9),
                    Text(tab.label),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: contentWorkspaceTabHeight(context),
            child: TabBarView(
              children: [
                OverviewFormWidget(
                  title: 'Category Overview',
                  subtitle: 'Category configuration and general information',
                  icon: Icons.apps_outlined,
                  formIdentity: category.categoryId,
                  meta: categoryFormMeta,
                  initialData: category.toJson(),

                  showEditButton: true,
                  showAddButton: false,

                  onSubmit: (payload, mode) async {
                    if (mode == EntityMode.edit) {
                      context.read<CatalogBloc>().add(
                        SaveCategory(payload, id: category.categoryId),
                      );

                      // Important: this only dispatches the event.
                      // It does not await the API request.
                    }
                  },
                ),
                ModulesList(
                  modules: category.catalogModule,
                  title: category.name,
                  description: category.description,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabData {
  final String label;
  final IconData icon;

  const _CategoryTabData({required this.label, required this.icon});
}
