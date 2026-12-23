import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';
import 'package:ud_sass_app/core/widgets/components/status_badge.dart';
import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_state.dart';
import '../../models/catalog_module.dart';

import 'widgets/overview.dart';
import 'widgets/navigation.dart';
import 'widgets/features.dart';
//import 'widgets/dependencies.dart';

class ModuleDetailPage extends StatelessWidget {
  final String? selectedModuleId;

  const ModuleDetailPage({super.key, required this.selectedModuleId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        if (state.loading) {
          return const Loading();
        }

        final module = state.selectedModule;

        if (module == null) {
          return const PageStateView(
            type: PageStateType.empty,
            title: 'Module not found',
            message: 'The requested module could not be found.',
          );
        }

        return _ModuleWorkspace(
          key: ValueKey(module.moduleId),
          module: module,
          modules: state.modules,
        );
      },
    );
  }
}

// ============================================================
// Module Workspace
// ============================================================

class _ModuleWorkspace extends StatefulWidget {
  final CatalogModule module;
  final List<CatalogModule> modules;

  const _ModuleWorkspace({
    super.key,
    required this.module,
    required this.modules,
  });

  @override
  State<_ModuleWorkspace> createState() => _ModuleWorkspaceState();
}

class _ModuleWorkspaceState extends State<_ModuleWorkspace> {
  EntityMode _mode = EntityMode.view;

  void _changeMode(EntityMode mode) {
    setState(() {
      _mode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: module.name,
            description: module.description,
            selectorItems: [
              for (final item in widget.modules)
                DropdownMenuItem<String>(
                  value: item.moduleId,
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selectedValue: module.moduleId,
            selectorTitle: 'Select module',
            selectorDescription: module.description,
            onSelectionChanged: (moduleId) {
              if (moduleId != null && moduleId != module.moduleId) {
                context.go('/catalog-modules/$moduleId');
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
                Icons.widgets_outlined,
                color: theme.colorScheme.primary,
                size: 42,
              ),
            ),
            status: AppStatusBadge(
              label: module.isActive ? 'Active' : 'Inactive',
              type: module.isActive
                  ? AppStatusType.active
                  : AppStatusType.inactive,
            ),
            metadata: [
              PageHeaderMetadata(
                icon: Icons.category_outlined,
                label: module.category?['name'] ?? 'Uncategorized',
              ),
              PageHeaderMetadata(
                icon: Icons.apps_outlined,
                label: module.application?['name'] ?? 'Unknown Application',
              ),
              PageHeaderMetadata(icon: Icons.code, label: module.moduleCode),
              if (module.isCore)
                const PageHeaderMetadata(
                  icon: Icons.star_outline,
                  label: 'Core Module',
                ),
            ],
          ),

          const SizedBox(height: 20),

          _ModuleTabs(module: module, mode: _mode, onModeChanged: _changeMode),
        ],
      ),
    );
  }
}

// ============================================================
// Module Tabs
// ============================================================

class _ModuleTabs extends StatelessWidget {
  final CatalogModule module;
  final EntityMode mode;
  final ValueChanged<EntityMode> onModeChanged;

  const _ModuleTabs({
    required this.module,
    required this.mode,
    required this.onModeChanged,
  });

  static const _tabs = [
    _ModuleTabData(label: 'Overview', icon: Icons.dashboard_outlined),
    _ModuleTabData(label: 'Navigation', icon: Icons.account_tree_outlined),
    _ModuleTabData(label: 'Features', icon: Icons.extension_outlined),
    //_ModuleTabData(label: 'Dependencies', icon: Icons.link_outlined),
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
                ModuleOverviewWidget(module: module),

                ModuleNavigationWidget(
                  navigation: module.navigation,
                  onCreate: () {
                    // Open create navigation form.
                  },
                  onEdit: () {
                    // Open edit navigation form.
                  },
                ),

                ModuleFeaturesWidget(
                  features: module.features,
                  onCreate: () {
                    // Open create feature form.
                  },
                  onEdit: (feature) {
                    // Open edit feature form.
                  },
                ),

                // Dependencies are currently not part of the
                // CatalogModule model, so pass an empty list.
                // ModuleDependenciesWidget(
                //   dependencies: const [],
                //   onCreate: () {
                //     // Open create dependency form.
                //   },
                //   onEdit: (dependency) {
                //     // Open edit dependency form.
                //   },
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleTabData {
  final String label;
  final IconData icon;

  const _ModuleTabData({required this.label, required this.icon});
}
