import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/widgets/components/retry_page_state.dart';
import 'package:ud_sass_app/core/widgets/components/search_empty_state.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';
import 'package:ud_sass_app/routes/app_routes_constants.dart';

import '../bloc/metadata_bloc.dart';
import '../bloc/metadata_event.dart';
import '../bloc/metadata_state.dart';
import '../repository/metadata_repository.dart';
import '../models/metadata_module.dart';

class MetadataModules extends StatelessWidget {
  const MetadataModules({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MetadataBloc>(
      create: (_) => MetadataBloc(
        repository: LocalMetadataRepository(
          baseUrl: ProfileConstants.api.toString(),
        ),
      )..add(const LoadMetadataModules()),
      child: const _MetadataDesignerContent(),
    );
  }
}

class _MetadataDesignerContent extends StatelessWidget {
  const _MetadataDesignerContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetadataBloc, MetadataState>(
      builder: (context, state) {
        if (state.loadError != null && state.allMetadata.isEmpty) {
          return RetryPageState(
            icon: Icons.error_outline,
            title: 'Unable to load metadata modules',
            message: state.loadError!,
            action: FilledButton.icon(
              onPressed: () {
                context.read<MetadataBloc>().add(
                  const LoadMetadataModules(forceRefresh: true),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          );
        }
        return EntityListPage<MetaModule>(
          title: 'Meta Designer Tool',
          description: 'Manage and configure your metadata modules.',
          items: state.allMetadata,
          titleBuilder: (module) => module.moduleName,
          subtitleBuilder: (module) => module.moduleCode,
          descriptionBuilder: (module) =>
              module.description ?? module.apiBasePath,
          iconBuilder: (_) => Icons.view_module_outlined,
          statusBuilder: (module) =>
              module.isActive ? EntityStatus.active : EntityStatus.inactive,
          metadataBuilder: (module) => [
            EntityMetadata(
              label: module.apiBasePath,
              icon: Icons.table_chart_outlined,
              color: Colors.blue,
            ),
            if (module.currentVersion > 0)
              EntityMetadata(
                label: 'v${module.currentVersion}',
                icon: Icons.layers_outlined,
                color: Colors.green,
              ),
          ],
          // stats: [
          //   EntityStat(
          //     label: 'Total Modules',
          //     value: state.allMetadata.length.toString(),
          //     icon: Icons.view_module_outlined,
          //     color: Colors.blue,
          //   ),
          //   EntityStat(
          //     label: 'Active',
          //     value: activeModules.toString(),
          //     icon: Icons.check_circle_outline,
          //     color: Colors.green,
          //   ),
          //   EntityStat(
          //     label: 'Inactive',
          //     value: inactiveModules.toString(),
          //     icon: Icons.pause_circle_outline,
          //     color: Colors.orange,
          //   ),
          // ],
          createButtonLabel: 'Add Module',
          onCreate: () {
            context.go(
              ApplicationRoutesConstants.metadataModuleNew,
              extra: MetaModule.empty(),
            );
          },
          onTap: (module) {
            context.read<MetadataBloc>().add(SelectEntityMetadata(module));
            context.go(
              ApplicationRoutesConstants.metadataModule(module.moduleId),
            );
          },
          loading: state.isLoadingModules,
          error: state.allMetadata.isEmpty ? state.loadError : null,
          // errorWidget: state.loadError == null || state.allMetadata.isNotEmpty
          //     ? null
          //     : RetryPageState(
          //         icon: Icons.error_outline,
          //         title: 'Unable to load metadata modules',
          //         message: state.loadError!,
          //         action: FilledButton.icon(
          //           onPressed: () {
          //             context.read<MetadataBloc>().add(
          //               const LoadMetadataModules(forceRefresh: true),
          //             );
          //           },
          //           icon: const Icon(Icons.refresh),
          //           label: const Text('Retry'),
          //         ),
          //       ),
          onRetry: () {
            context.read<MetadataBloc>().add(
              const LoadMetadataModules(forceRefresh: true),
            );
          },
          headerActions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: () {
                context.read<MetadataBloc>().add(
                  const LoadMetadataModules(forceRefresh: true),
                );
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
          searchEmptyBuilder: (context, query, onClear) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SearchEmptyState(
                  query: query,
                  entityName: 'metadata modules',
                  onClear: onClear,
                  onCreate: () {
                    context.go(
                      ApplicationRoutesConstants.metadataModuleNew,
                      extra: MetaModule.empty(),
                    );
                  },
                  createButtonLabel: 'Add Module',
                ),
              ),
            ),
          ),
          showStatistics: true,
          showSearch: true,
          showStatusFilter: true,
          showFilters: true,
          showGrid: true,
          showPagination: true,
          pageSize: 8,
          maxGridColumns: 4,
          gridItemHeight: 130,
        );
      },
    );
  }
}
