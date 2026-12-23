import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/core/widgets/list/entity_model.dart';
import 'package:ud_sass_app/core/widgets/list/entity_view_page.dart';

import '../../models/catalog_module.dart';
import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import 'config/catalog_module_form_meta.dart ';

class CatalogModulesView extends StatefulWidget {
  final String? selectedModuleId;

  const CatalogModulesView({super.key, required this.selectedModuleId});

  @override
  State<CatalogModulesView> createState() => _CatalogModulesViewState();
}

class _CatalogModulesViewState extends State<CatalogModulesView> {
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

        return EntityViewPage<CatalogModule>(
          key: ValueKey(widget.selectedModuleId),
          title: 'Modules',
          description: 'Explore and manage catalog modules',
          items: modules,
          selectedKey: widget.selectedModuleId,
          formMeta: catalogModuleFormMeta,
          keyBuilder: (module) => module.moduleId,
          titleBuilder: (module) => module.name,
          subtitleBuilder: (module) => module.moduleCode,
          descriptionBuilder: (module) => module.description ?? '',
          iconBuilder: (_) => Icons.widgets_outlined,
          statusBuilder: (module) =>
              module.isActive ? EntityStatus.active : EntityStatus.inactive,
          formDataBuilder: (module) => {
            ...?module.responseData,
            ...module.toJson(),
          },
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
