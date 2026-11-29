import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_event.dart';
import '../bloc/catalog_state.dart';
import '../widgets/catalog_page_header.dart';
import '../widgets/catalog_crud_dialog.dart';
import '../widgets/catalog_status_badge.dart';

class ModuleCategoriesPage extends StatelessWidget {
  const ModuleCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CatalogPageHeader(
              title: 'Module Categories',
              subtitle: 'Organize modules within an application',
              action: FilledButton.icon(
                onPressed: state.selectedApplicationId == null
                    ? null
                    : () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Category'),
              ),
            ),
            if (state.selectedApplicationId == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Select an application first.'),
              )
            else if (state.loading)
              const LinearProgressIndicator()
            else
              Expanded(
                child: ListView.builder(
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.category_outlined),
                        title: Text(category.name),
                        subtitle: Text(category.categoryCode),
                        trailing: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CatalogStatusBadge(active: category.isActive),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _showForm(context, category: category),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context.read<CatalogBloc>().add(
                                DeleteCategory(category.categoryId),
                              ),
                            ),
                          ],
                        ),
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

  void _showForm(BuildContext context, {dynamic category}) {
    final applicationId = context
        .read<CatalogBloc>()
        .state
        .selectedApplicationId!;

    showDialog(
      context: context,
      builder: (_) => CatalogCrudDialog(
        title: category == null ? 'Create Category' : 'Edit Category',
        initialValues: {
          'category_code': category?.categoryCode ?? '',
          'name': category?.name ?? '',
          'description': category?.description ?? '',
        },
        fields: ['category_code', 'name', 'description'],
        onSave: (data) => context.read<CatalogBloc>().add(
          SaveCategory({
            ...data,
            'application_id': applicationId,
          }, id: category?.categoryId),
        ),
      ),
    );
  }
}
