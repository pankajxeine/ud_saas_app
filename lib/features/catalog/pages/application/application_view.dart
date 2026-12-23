import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';
import 'package:ud_sass_app/core/widgets/components/status_badge.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_content.dart';

import '../../widgets/modules_list.dart';
import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_state.dart';

import '../../models/catalog_application.dart';
import '../../models/catalog_module.dart';

class ApplicationDetailPage extends StatelessWidget {
  const ApplicationDetailPage({super.key, required this.applicationId});
  final String applicationId;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        if (state.loading) {
          return const Loading();
        }

        final application = state.selectedApplication;

        if (application == null) {
          return const PageStateView(
            type: PageStateType.empty,
            title: 'Application not found',
            message: 'The requested application could not be found.',
          );
        }

        return _ApplicationWorkspace(
          application: application,
          applications: state.applications,
        );
      },
    );
  }
}

class _ApplicationWorkspace extends StatelessWidget {
  final CatalogApplication application;
  final List<CatalogApplication> applications;

  const _ApplicationWorkspace({
    required this.application,
    required this.applications,
  });

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);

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
                        title: application.name,
                        description: application.description,
                        selectorItems: [
                          for (final item in applications)
                            DropdownMenuItem<String>(
                              value: item.applicationId,
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        selectedValue: application.applicationId,
                        selectorTitle: 'Select application',
                        selectorDescription: application.description,
                        onSelectionChanged: (applicationId) {
                          if (applicationId != null &&
                              applicationId != application.applicationId) {
                            context.go('/applications/$applicationId');
                          }
                        },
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
                          label: application.isActive ? 'Active' : 'Inactive',
                          type: application.isActive
                              ? AppStatusType.active
                              : AppStatusType.inactive,
                        ),
                        metadata: [
                          PageHeaderMetadata(
                            icon: Icons.apartment_outlined,
                            label:
                                application.industry?['name']?.toString() ??
                                'Industry not specified',
                          ),
                          PageHeaderMetadata(
                            icon: Icons.language,
                            label:
                                application.baseDomain ??
                                'Domain not specified',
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
                      _ApplicationCategoryWorkspace(application: application),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ApplicationCategoryWorkspace extends StatelessWidget {
  final CatalogApplication application;

  const _ApplicationCategoryWorkspace({required this.application});

  static const _categoryIcons = <IconData>[
    Icons.settings_outlined,
    Icons.language,
    Icons.desktop_windows_outlined,
    Icons.mail_outline,
    Icons.storage_outlined,
    Icons.shield_outlined,
    Icons.cloud_upload_outlined,
    Icons.analytics_outlined,
    Icons.widgets_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final categories = application.catalogModuleCategory;

    if (categories.isEmpty) {
      return const PageStateView(
        type: PageStateType.empty,
        title: 'No categories available',
        message: 'Create a category to organize this application.',
      );
    }

    return DefaultTabController(
      length: categories.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorWeight: 3,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant,
            tabs: List.generate(categories.length, (index) {
              final category = categories[index];

              return Tab(
                height: 58,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _categoryIcons[index % _categoryIcons.length],
                      size: 20,
                    ),
                    const SizedBox(width: 9),
                    Text(category.name),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: contentWorkspaceTabHeight(context),
            child: TabBarView(
              children: categories.map((category) {
                final categoryModules = application.catalogModule
                    .where((module) => module.categoryId == category.categoryId)
                    .toList();

                return ModulesList(
                  modules: categoryModules,
                  title: category.name,
                  description: category.description,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
