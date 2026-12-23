import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ud_sass_app/core/widgets/list/entity_model.dart';
import 'package:ud_sass_app/core/widgets/list/entity_view_page.dart';

import '../../models/catalog_category.dart';
import '../../bloc/catalog_bloc.dart';
import '../../bloc/catalog_event.dart';
import '../../bloc/catalog_state.dart';
import 'config/catalog_category_form_meta.dart';

class CatalogCategoriesView extends StatefulWidget {
  final String? selectedCategoryId;

  const CatalogCategoriesView({super.key, required this.selectedCategoryId});

  @override
  State<CatalogCategoriesView> createState() => _CatalogCategoriesViewState();
}

class _CatalogCategoriesViewState extends State<CatalogCategoriesView> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        final categories = state.categories.isNotEmpty
            ? List<CatalogModuleCategory>.of(state.categories)
            : state.selectedCategory == null
            ? <CatalogModuleCategory>[]
            : [state.selectedCategory!];

        final selectedIndex = categories.indexWhere(
          (category) => category.categoryId == widget.selectedCategoryId,
        );

        if (selectedIndex > 0) {
          categories.insert(0, categories.removeAt(selectedIndex));
        }

        return EntityViewPage<CatalogModuleCategory>(
          key: ValueKey(widget.selectedCategoryId),
          title: 'Categories',
          description: 'Explore and manage catalog categories',
          items: categories,
          selectedKey: widget.selectedCategoryId,
          formMeta: categoryFormMeta,
          keyBuilder: (category) => category.categoryId,
          titleBuilder: (category) => category.name,
          subtitleBuilder: (category) => category.categoryCode,
          descriptionBuilder: (category) => category.description ?? '',
          iconBuilder: (_) => Icons.category_outlined,
          statusBuilder: (category) =>
              category.isActive ? EntityStatus.active : EntityStatus.inactive,
          formDataBuilder: (category) => {
            ...?category.responseData,
            ...category.toJson(),
          },
          onSave: (category, data) async {
            final payload = category.toJson()..addAll(data);

            context.read<CatalogBloc>().add(
              SaveCategory(payload, id: category.categoryId),
            );
          },
          onSelected: (category) {
            context.goNamed(
              'catalog_categories_detail',
              pathParameters: {'categories_id': category.categoryId},
            );
          },
          loading: state.loading,
          error: state.error,
          onRetry: () {
            final categoryId = widget.selectedCategoryId;

            if (categoryId != null) {
              context.read<CatalogBloc>().add(SelectCategory(categoryId));
            } else {
              context.read<CatalogBloc>().add(LoadCategories());
            }
          },
        );
      },
    );
  }
}
