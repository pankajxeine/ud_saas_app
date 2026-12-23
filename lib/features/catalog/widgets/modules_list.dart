import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import 'package:ud_sass_app/core/widgets/list/entity_card.dart';
import 'package:ud_sass_app/core/widgets/list/entity_model.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_content.dart';

import '../models/catalog_module.dart';

class ModulesList extends StatelessWidget {
  final List<CatalogModule> modules;
  final String title;
  final String? description;

  const ModulesList({
    super.key,
    required this.modules,
    required this.title,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return ContentWorkspace(
      title: title,
      subtitle: description,
      icon: Icons.settings_outlined,
      expandContent: true,
      headerTrailing: Text(
        '${modules.length} Modules',
        style: Theme.of(context).textTheme.labelLarge,
      ),
      child: modules.isEmpty
          ? const PageStateView(
              type: PageStateType.empty,
              title: 'No modules available',
              message: 'There are no modules in this category yet.',
            )
          : EntityListContent<CatalogModule>(
              items: modules,
              // onRetry: () {
              //   context.read<CatalogBloc>().add(LoadModules(applicationId));
              // },
              emptyTitle: 'No modules found',
              emptyMessage: 'Create your first module.',
              // onCreate: onCreate,
              maxGridColumns: 3,
              //minGridItemWidth: 280,
              gridItemHeight: 170,
              itemBuilder: (context, module, layout) {
                return _ModuleCard(module: module);
              },
            ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final CatalogModule module;

  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    final metadata = <EntityMetadata>[
      EntityMetadata(label: module.moduleCode, icon: Icons.code_outlined),
      if (module.category?['name'] != null)
        EntityMetadata(
          label: module.category!['name'].toString(),
          icon: Icons.category_outlined,
        ),
    ];

    return EntityCard<CatalogModule>(
      item: module,
      title: module.name,
      subtitle: module.moduleCode,
      description: module.description,
      icon: Icons.widgets_outlined,
      status: module.isActive ? EntityStatus.active : EntityStatus.inactive,
      metadata: metadata,
      layout: EntityCardLayout.grid,
      onTap: () {
        // Navigate to module detail using module.moduleId.
        context.go('/catalog-modules/${module.moduleId}');
      },
    );
  }
}
