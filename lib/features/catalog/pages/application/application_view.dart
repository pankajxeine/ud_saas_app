import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/core/config/environment.dart';
import 'package:ud_sass_app/core/widgets/components/loading.dart';
import 'package:ud_sass_app/core/widgets/components/page_header.dart';
import 'package:ud_sass_app/core/widgets/components/status_badge.dart';

import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_state.dart';
import '../../bloc/catalog_event.dart';

import '../../models/catalog_application.dart';
import '../../models/catalog_module.dart';
import '../../models/catalog_category.dart';

import '../../services/catalog_service.dart';

class ApplicationDetailPage extends StatelessWidget {
  const ApplicationDetailPage({super.key, required this.applicationId});
  final String applicationId;
  @override
  Widget build(BuildContext context) {
    return BlocProvider<CatalogBloc>(
      create: (_) => CatalogBloc(
        CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
      )..add(LoadApplicationDetail(applicationId)),
      child: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: Loading());
          }

          final application = state.selectedApplication;

          if (application == null) {
            return const Center(child: Text('Application is empty'));
          }

          return _ApplicationWorkspace(application: application);
        },
      ),
    );
  }
}

class _ApplicationWorkspace extends StatelessWidget {
  final CatalogApplication application;

  const _ApplicationWorkspace({required this.application});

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
                        status: const AppStatusBadge(
                          label: 'Active',
                          type: AppStatusType.active,
                        ),
                        metadata: [
                          PageHeaderMetadata(
                            icon: Icons.apartment_outlined,
                            label:
                                application.industry?['name']?.toString() ??
                                'Industry not specified',
                          ),
                          const PageHeaderMetadata(
                            icon: Icons.language,
                            label: 'https://cpanel.example.com',
                          ),
                          const PageHeaderMetadata(
                            icon: Icons.layers_outlined,
                            label: 'Multi-Tenant',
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

// class _ApplicationHeader extends StatelessWidget {
//   final CatalogApplication application;

//   const _ApplicationHeader({required this.application});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     // Industry is dynamic and therefore accessed as a Map.
//     final industry = application.industry;

//     final industryName =
//         industry?['name']?.toString() ??
//         industry?['industry_name']?.toString() ??
//         industry?['industry_code']?.toString() ??
//         'Industry not specified';

//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 112,
//             height: 112,
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFEEE6),
//               borderRadius: BorderRadius.circular(18),
//             ),
//             child: const Icon(
//               Icons.web_asset_rounded,
//               color: Colors.deepOrange,
//               size: 58,
//             ),
//           ),
//           const SizedBox(width: 26),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   application.name,
//                   style: theme.textTheme.headlineMedium?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   application.description ?? '',
//                   style: theme.textTheme.bodyLarge,
//                 ),
//                 const SizedBox(height: 18),
//                 Wrap(
//                   spacing: 16,
//                   runSpacing: 10,
//                   crossAxisAlignment: WrapCrossAlignment.center,
//                   children: [
//                     _StatusBadge(label: 'Active', color: Colors.green),
//                     _InfoItem(
//                       icon: Icons.apartment_outlined,
//                       label: industryName,
//                     ),
//                     const _InfoItem(
//                       icon: Icons.language,
//                       label: 'https://cpanel.example.com',
//                     ),
//                     const _InfoItem(
//                       icon: Icons.layers_outlined,
//                       label: 'Multi-Tenant',
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 16),
//           OutlinedButton.icon(
//             onPressed: () {
//               // Open application edit page.
//             },
//             icon: const Icon(Icons.edit_outlined),
//             label: const Text('Edit'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _StatusBadge extends StatelessWidget {
//   final String label;
//   final Color color;

//   const _StatusBadge({required this.label, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.12),
//         borderRadius: BorderRadius.circular(30),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.circle, size: 9, color: color),
//           const SizedBox(width: 7),
//           Text(
//             label,
//             style: TextStyle(color: color, fontWeight: FontWeight.w600),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _InfoItem extends StatelessWidget {
//   final IconData icon;
//   final String label;

//   const _InfoItem({required this.icon, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, size: 18),
//         const SizedBox(width: 7),
//         Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
//       ],
//     );
//   }
// }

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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text('No categories available'),
        ),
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
            height: 620,
            child: TabBarView(
              children: categories.map((category) {
                final categoryModules = application.catalogModule
                    .where((module) => module.categoryId == category.categoryId)
                    .toList();

                return _CategoryContent(
                  category: category,
                  modules: categoryModules,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryContent extends StatelessWidget {
  final CatalogModuleCategory category;
  final List<CatalogModule> modules;

  const _CategoryContent({required this.category, required this.modules});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.settings_outlined,
                size: 30,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${modules.length} Modules',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Expanded(
            child: modules.isEmpty
                ? const Center(
                    child: Text('No modules available in this category'),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 800
                          ? 3
                          : constraints.maxWidth >= 500
                          ? 2
                          : 1;

                      return GridView.builder(
                        itemCount: modules.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 176,
                        ),
                        itemBuilder: (context, index) {
                          return _ModuleCard(module: modules[index]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final CatalogModule module;

  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to module detail using your AppNavigation.
          // AppNavigation should receive module.moduleId.
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.widgets_outlined,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        module.description ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.circle, size: 10, color: Colors.green),
                        const SizedBox(width: 6),
                        Text(
                          'Active',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward,
                          size: 19,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
