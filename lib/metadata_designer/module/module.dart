import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';
import 'package:ud_sass_app/core/widgets/components/status_badge.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/retry_page_state.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';

import 'package:ud_sass_app/routes/app_routes_constants.dart';

import '../bloc/metadata_bloc.dart';
import '../bloc/metadata_event.dart';
import '../bloc/metadata_state.dart';
import '../repository/metadata_repository.dart';
import '../models/metadata_module.dart';
import '../models/metadata_module_version.dart';

import 'components/module_version_card.dart';

class MetadataModule extends StatelessWidget {
  const MetadataModule({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MetadataBloc>(
      create: (_) => MetadataBloc(
        repository: LocalMetadataRepository(
          baseUrl: ProfileConstants.api.toString(),
        ),
      )..add(LoadMetadataModuleById(moduleId: moduleId)),
      child: BlocBuilder<MetadataBloc, MetadataState>(
        builder: (context, state) {
          if (state.isLoadingModules) {
            return const Center(child: Loading());
          }

          final module = state.module;

          if (module == null) {
            if (state.loadError != null) {
              return RetryPageState(
                icon: Icons.error_outline,
                title: 'Unable to load module',
                message: state.loadError!,
                action: FilledButton.icon(
                  onPressed: () {
                    context.read<MetadataBloc>().add(
                      LoadMetadataModuleById(
                        moduleId: moduleId,
                        forceRefresh: true,
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              );
            }
            return const Center(child: Text('Module is empty'));
          }

          return Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PageHeader(
                              title: module.moduleName,
                              description: module.description,
                              leading: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEEE6),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(
                                  Icons.web_asset_rounded,
                                  color: Colors.deepOrange,
                                  size: 58,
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
                                  icon: Icons.storage_outlined,
                                  label: module.schemaName,
                                ),
                                PageHeaderMetadata(
                                  icon: Icons.table_chart_outlined,
                                  label: module.tableName,
                                ),
                                PageHeaderMetadata(
                                  icon: Icons.api_outlined,
                                  label: module.apiBasePath.isEmpty
                                      ? 'Not set'
                                      : module.apiBasePath,
                                ),
                                PageHeaderMetadata(
                                  icon: Icons.layers_outlined,
                                  label: module.currentVersion == 0
                                      ? 'Not created'
                                      : 'v${module.currentVersion}',
                                ),
                              ],
                              actions: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    // Open application edit page.
                                  },
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Edit'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _ModuleVersionsSection(module: module),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          // return PageResponsiveLayout(
          //   header: const _Header(),
          //   desktopChild: _DesktopModuleLayout(module: module),
          //   mobileChild: _MobileModuleLayout(module: module),
          // );
        },
      ),
    );
  }
}

class _ModuleVersionsSection extends StatelessWidget {
  const _ModuleVersionsSection({required this.module});

  final MetaModule module;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final versions = module.metaModuleVersions;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Schema Versions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${versions.length} versions available',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Add version',
                  onPressed: () => _addVersion(context),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            EntityListContent<MetaModuleVersion>(
              items: versions,
              isEmpty: versions.isEmpty,
              itemBuilder: (context, version, _) => ModuleVersionCard(
                version: version,
                onTap: () => _openVersion(context, version),
              ),
              isGridView: true,
              showGrid: true,
              maxGridColumns: 4,
              gridItemHeight: 140,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              listItemSpacing: 8,
              emptyTitle: 'No schema versions',
              emptyMessage: 'Create a version to define this module schema.',
              onCreate: () => _addVersion(context),
              createButtonLabel: 'Add Version',
            ),
          ],
        ),
      ),
    );
  }

  void _addVersion(BuildContext context) {
    context.push(
      ApplicationRoutesConstants.metadataVersionNew(module.moduleId),
    );
  }

  void _openVersion(BuildContext context, MetaModuleVersion version) {
    final versionId = version.moduleVersionId;
    if (versionId == null || versionId.isEmpty) return;

    context.read<MetadataBloc>().add(
      SelectModuleVersionMetadata(module: module, version: version),
    );
    context.go(
      ApplicationRoutesConstants.metadataVersion(module.moduleId, versionId),
    );
  }
}
