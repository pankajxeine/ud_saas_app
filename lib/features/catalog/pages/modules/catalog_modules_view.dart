import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import 'sample_modules_widget.dart';

class CatalogModulesView extends StatefulWidget {
  final String? selectedModuleId;
  // final ValueChanged<String> onModuleSelected;
  // final ValueChanged<CatalogModule>? onEdit;

  const CatalogModulesView({super.key, required this.selectedModuleId});

  @override
  State<CatalogModulesView> createState() => _CatalogModulesViewState();
}

class _CatalogModulesViewState extends State<CatalogModulesView> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        final modules = state.modules;

        print('Modules: ${modules.length}');
        return MetadataModulesPage(
          modules: modules.map((item) {
            return ModuleRecord(
              id: item.moduleId,
              name: item.name,
              code: item.moduleCode,
              description: item.description ?? '',
              application: item.applicationId,
              version: '1.0.0',
              status: item.isActive ? 'Active' : 'Inactive',
              icon: Icons.widgets_outlined,
            );
          }).toList(),
          onEdit: (module) {
            // Open your existing AddModulePage in edit mode,
            // or navigate to your module editor.
          },
          onModuleSelected: (module) {
            debugPrint('Selected module: ${module.id}');
          },
        );
      },
    );
  }

  // Desktop: Modules list + selected module details
}
