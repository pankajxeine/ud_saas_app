import 'package:material_ui/material_ui.dart';
import '../models/catalog_navigation.dart';

class CatalogNavigationTree extends StatelessWidget {
  final List<CatalogNavigation> items;
  final ValueChanged<CatalogNavigation> onEdit;
  final ValueChanged<CatalogNavigation> onDelete;

  const CatalogNavigationTree({
    super.key,
    required this.items,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final roots = items.where((e) => e.parentNavigationId == null).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Column(
      children: roots.map((item) => _item(context, item, 0)).toList(),
    );
  }

  Widget _item(BuildContext context, CatalogNavigation item, int depth) {
    final children =
        items.where((e) => e.parentNavigationId == item.navigationId).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 22.0),
          child: Card(
            child: ListTile(
              leading: Icon(
                item.children.isNotEmpty
                    ? Icons.folder_outlined
                    : Icons.article_outlined,
              ),
              title: Text(item.label),
              subtitle: Text(
                '${item.navigationCode}  •  ${item.path ?? item.pageType}',
              ),
              trailing: Wrap(
                spacing: 4,
                children: [
                  Icon(
                    item.isEnabled ? Icons.check_circle : Icons.cancel,
                    color: item.isEnabled ? Colors.green : Colors.grey,
                    size: 18,
                  ),
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => onEdit(item),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onDelete(item),
                  ),
                ],
              ),
            ),
          ),
        ),
        ...children.map((child) => _item(context, child, depth + 1)),
      ],
    );
  }
}
