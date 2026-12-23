import 'package:material_ui/material_ui.dart';

import 'entity_card.dart';
import 'stat_card.dart';
import '../components/page_state_view.dart';

class EntityListContent<T> extends StatelessWidget {
  const EntityListContent({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.isEmpty,
    this.loading = false,
    this.error,
    this.onRetry,
    this.emptyWidget,
    this.errorWidget,
    this.emptyTitle = 'No items found',
    this.emptyMessage = 'Create your first item to get started.',
    this.onCreate,
    this.createButtonLabel = 'Create',
    this.isGridView = true,
    this.showGrid = true,
    this.maxGridColumns = 4,
    this.gridItemHeight = 140,
    this.listItemSpacing = 10,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, EntityCardLayout layout)
  itemBuilder;
  final bool? isEmpty;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final Widget? emptyWidget;
  final Widget? errorWidget;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback? onCreate;
  final String createButtonLabel;
  final bool isGridView;
  final bool showGrid;
  final int maxGridColumns;
  final double gridItemHeight;
  final double listItemSpacing;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const PageStateView(type: PageStateType.loading);
    }

    if (error != null) {
      return errorWidget ?? ErrorState(message: error!, onRetry: onRetry);
    }

    if (isEmpty ?? items.isEmpty) {
      return emptyWidget ??
          EmptyState(
            title: emptyTitle,
            message: emptyMessage,
            onCreate: onCreate,
            createButtonLabel: createButtonLabel,
          );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (isGridView && showGrid) {
          final columns = _calculateColumns(constraints.maxWidth);
          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            shrinkWrap: shrinkWrap,
            physics: physics,
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: gridItemHeight,
            ),
            itemBuilder: (context, index) =>
                itemBuilder(context, items[index], EntityCardLayout.grid),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 8),
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: listItemSpacing),
          itemBuilder: (context, index) =>
              itemBuilder(context, items[index], EntityCardLayout.list),
        );
      },
    );
  }

  int _calculateColumns(double width) {
    final maxColumns = maxGridColumns.clamp(1, 6);

    if (width >= 1500) return maxColumns;
    if (width >= 800) return maxColumns.clamp(1, 3);
    if (width >= 600) return maxColumns.clamp(1, 2);
    return 1;
  }
}
