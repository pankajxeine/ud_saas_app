import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_event.dart';
import '../bloc/catalog_state.dart';
import '../widgets/catalog_page_header.dart';
import '../widgets/catalog_crud_dialog.dart';
import '../widgets/catalog_status_badge.dart';
import 'module_detail_page.dart';

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CatalogPageHeader(
              title: 'Modules',
              subtitle: 'Manage application modules and configuration',
              action: FilledButton.icon(
                onPressed: state.selectedApplicationId == null
                    ? null
                    : () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Module'),
              ),
            ),
            const SizedBox(height: 16),
            if (state.selectedApplicationId == null)
              const Text('Select an application first.')
            else if (state.loading)
              const LinearProgressIndicator()
            else
              Expanded(
                child: ListView.builder(
                  itemCount: state.modules.length,
                  itemBuilder: (context, index) {
                    final module = state.modules[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.extension_outlined),
                        title: Text(module.name),
                        subtitle: Text(module.moduleCode),
                        trailing: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CatalogStatusBadge(active: module.isActive),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _showForm(context, module: module),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context.read<CatalogBloc>().add(
                                DeleteModule(module.moduleId),
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                        onTap: () {
                          context.read<CatalogBloc>().add(
                            SelectModule(module.moduleId),
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ModuleDetailPage(moduleId: module.moduleId),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context, {dynamic module}) {
    final appId = context.read<CatalogBloc>().state.selectedApplicationId!;

    showDialog(
      context: context,
      builder: (_) => CatalogCrudDialog(
        title: module == null ? 'Create Module' : 'Edit Module',
        initialValues: {
          'module_code': module?.moduleCode ?? '',
          'name': module?.name ?? '',
          'description': module?.description ?? '',
          'category_id': module?.categoryId ?? '',
        },
        fields: ['module_code', 'name', 'description', 'category_id'],
        onSave: (data) => context.read<CatalogBloc>().add(
          SaveModule({
            ...data,
            'application_id': appId,
            'category_id': data['category_id']?.toString().isEmpty == true
                ? null
                : data['category_id'],
          }, id: module?.moduleId),
        ),
      ),
    );
  }
}
