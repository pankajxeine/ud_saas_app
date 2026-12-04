import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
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
import '../meta_endpoints.dart';
import 'config/metadata_module_form_meta.dart';

class MetadataModules extends StatefulWidget {
  const MetadataModules({super.key});

  @override
  State<MetadataModules> createState() => _MetadataModulesState();
}

class _MetadataModulesState extends State<MetadataModules> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetadataBloc, MetadataState>(
      builder: (context, state) {
        final modules = state.allMetadata;

        final filteredModules = modules.where((module) {
          final query = _searchQuery.toLowerCase();

          return module.moduleName.toLowerCase().contains(query) ||
              module.moduleCode.toLowerCase().contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // _buildHeader(context),

            // _buildToolbar(context),
            if (state.isLoadingModules && modules.isNotEmpty) const Loading(),
            Expanded(child: _buildContent(context, state, filteredModules)),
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
    MetadataState state,
    List modules,
  ) {
    if (state.isLoadingModules && state.allMetadata.isEmpty) {
      return const Center(child: Loading());
    }

    if (state.loadError != null && state.allMetadata.isEmpty) {
      return RetryPageState(
        icon: Icons.error_outline,
        title: 'Unable to load Modules',
        message: state.loadError!,
        action: FilledButton.icon(
          onPressed: () {
            context.read<MetadataBloc>().add(const LoadMetadataModules());
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    final activeModules = state.allMetadata
        .where((app) => app.isActive)
        .toList();

    final inactiveModules = state.allMetadata
        .where((app) => !app.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_searchQuery.isNotEmpty && modules.isEmpty)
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
          child: EntityListPage<MetaModule>(
            title: 'Modules',
            description: 'Explore and manage metadata modules',

            items: state.allMetadata,
            formMeta: metadataModuleFormMeta,

            titleBuilder: (module) => module.moduleName,

            subtitleBuilder: (module) => module.description ?? '',

            iconBuilder: (module) => Icons.apps_outlined,

            statusBuilder: (module) =>
                module.isActive ? EntityStatus.active : EntityStatus.inactive,

            stats: [
              EntityStat(
                label: 'Total Modules',
                value: state.allMetadata.length.toString(),
                icon: Icons.apps_rounded,
                color: Colors.blue,
              ),
              EntityStat(
                label: 'Active',
                value: activeModules.length.toString(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              EntityStat(
                label: 'Inactive',
                value: inactiveModules.length.toString(),
                icon: Icons.pause_circle_outline,
                color: Colors.orange,
              ),
            ],

            // appliedFilterCount: state.activeFilterCount,
            onClearFilters: () {
              //context.read<MetadataBloc>().add(ClearApplicationFilters());
            },

            onCreateSubmit: (data) async {
              context.read<MetadataBloc>().add(CreateNewModule(data));
            },

            onTap: (app) {
              print("app;ication Id: app.applicationId ");
              context.go(MetadataApiPaths.appModuleById(app.moduleId));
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
}
