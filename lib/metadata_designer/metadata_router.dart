import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ud_sass_app/core/navigation/app_route_definition.dart';

import 'bloc/metadata_bloc.dart';
import 'bloc/metadata_event.dart';

import 'modules/modules.dart';
import 'module/module.dart';

class MetadataRoutes {
  MetadataRoutes._();

  static final List<AppRouteDefinition> staticRoutes = [
    // ===========================================================
    // Metadata Modules
    // ===========================================================
    AppRouteDefinition(
      name: 'metadata_modules',
      path: '/metadata-modules',
      builder: (context, state) {
        final bloc = context.read<MetadataBloc>();

        if (bloc.state.allMetadata.isEmpty && !bloc.state.isLoadingModules) {
          bloc.add(const LoadMetadataModules());
        }

        return const MetadataModules();
      },
      label: 'Modules',
      localizationKey: 'metadata_modules',
      section: 'Metadata',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),
    AppRouteDefinition(
      name: 'module-entity',
      path: '/entity/f3560527-9d93-45ca-a58a-b21ff76ef314',
      builder: (context, state) {
        final bloc = context.read<MetadataBloc>();

        if (bloc.state.allMetadata.isEmpty && !bloc.state.isLoadingModules) {
          bloc.add(const LoadMetadataModules());
        }

        return const MetadataModules();
      },
      label: 'Entity',
      localizationKey: 'module_entity',
      section: 'Metadata',
      icon: 0xf8e5,
      showInSidebar: true,
      showInRail: true,
    ),

    // ===========================================================
    // Metadata Module Detail
    // ===========================================================
    AppRouteDefinition(
      name: 'metadata_module_detail',
      path: '/metadata-modules/:module_id',
      builder: (context, state) {
        final moduleId = state.pathParameters['module_id']!;

        return MetadataModule(moduleId: moduleId);
      },
      parentName: 'metadata_modules',
      label: 'Module Details',
      localizationKey: 'metadata_module_detail',
      section: 'Metadata',
      showInSidebar: false,
      showInRail: false,
      showInBottomBar: false,
    ),
  ];
}
