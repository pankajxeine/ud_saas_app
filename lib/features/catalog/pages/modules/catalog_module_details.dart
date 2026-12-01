import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/core/forms/helper/entity_meta_helper.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';

import '../../models/catalog_module.dart';
import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import 'generic_metadata_entity_page.dart';

class CatalogModulesView extends StatefulWidget {
  final String? selectedModuleId;

  const CatalogModulesView({super.key, required this.selectedModuleId});

  @override
  State<CatalogModulesView> createState() => _CatalogModulesViewState();
}

class _CatalogModulesViewState extends State<CatalogModulesView> {
  static final EntityMeta _moduleFormMeta = entityMetaFromJson({
    'entityName': 'Catalog module',
    'fields': [
      {
        'name': 'module_id',
        'label': 'Module ID',
        'type': 'text',
        'editable': false,
      },
      {
        'name': 'application_id',
        'label': 'Application ID',
        'type': 'text',
        'validationRules': {'required': true},
      },
      {'name': 'category_id', 'label': 'Category ID', 'type': 'text'},
      {
        'name': 'module_code',
        'label': 'Module code',
        'type': 'text',
        'validationRules': {'required': true},
      },
      {
        'name': 'name',
        'label': 'Module name',
        'type': 'text',
        'validationRules': {'required': true},
      },
      {'name': 'description', 'label': 'Description', 'type': 'textarea'},
      {'name': 'is_core', 'label': 'Core module', 'type': 'boolean'},
      {'name': 'is_active', 'label': 'Active', 'type': 'boolean'},
    ],
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        final modules = state.modules.isNotEmpty
            ? List<CatalogModule>.of(state.modules)
            : state.selectedModule == null
            ? <CatalogModule>[]
            : [state.selectedModule!];
        final selectedIndex = modules.indexWhere(
          (module) => module.moduleId == widget.selectedModuleId,
        );
        if (selectedIndex > 0) {
          modules.insert(0, modules.removeAt(selectedIndex));
        }

        final activeCount = modules.where((module) => module.isActive).length;

        return GenericMetadataEntityPage<CatalogModule>(
          key: ValueKey(widget.selectedModuleId),
          title: 'Modules',
          description: 'Explore and manage catalog modules',
          items: modules,
          formMeta: _moduleFormMeta,
          keyBuilder: (module) => module.moduleId,
          titleBuilder: (module) => module.name,
          subtitleBuilder: (module) => module.moduleCode,
          descriptionBuilder: (module) => module.description ?? '',
          iconBuilder: (_) => Icons.widgets_outlined,
          statusBuilder: (module) =>
              module.isActive ? EntityStatus.active : EntityStatus.inactive,
          formDataBuilder: (module) => module.toJson(),
          onSave: (module, data) async {
            final payload = module.toJson()..addAll(data);
            context.read<CatalogBloc>().add(
              SaveModule(payload, id: module.moduleId),
            );
          },
          onSelected: (module) {
            context.goNamed(
              'catalog_modules_detail',
              pathParameters: {'modules_id': module.moduleId},
            );
          },
          loading: state.loading,
          error: state.error,
          onRetry: () {
            final moduleId = widget.selectedModuleId;
            if (moduleId != null) {
              context.read<CatalogBloc>().add(SelectModule(moduleId));
            } else {
              context.read<CatalogBloc>().add(LoadModules());
            }
          },
        );
      },
    );
  }
}
