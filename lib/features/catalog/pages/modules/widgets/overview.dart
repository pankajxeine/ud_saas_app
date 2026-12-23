import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/components/overview_form.dart';

import '../../../bloc/catalog_bloc.dart';
import '../../../bloc/catalog_event.dart';
import '../../../models/catalog_module.dart';

import '../config/catalog_module_form_meta.dart';

class ModuleOverviewWidget extends StatelessWidget {
  final CatalogModule module;

  const ModuleOverviewWidget({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return OverviewFormWidget(
      title: 'Module Overview',
      subtitle: 'Module configuration and general information',
      icon: Icons.apps_outlined,
      formIdentity: module.moduleId,
      meta: catalogModuleFormMeta,
      initialData: module.toJson(),

      showEditButton: true,
      showAddButton: false,

      onSubmit: (payload, mode) async {
        if (mode == EntityMode.edit) {
          context.read<CatalogBloc>().add(
            SaveModule(payload, id: module.moduleId),
          );

          // Important: this only dispatches the event.
          // It does not await the API request.
        }
      },
    );
  }
}
