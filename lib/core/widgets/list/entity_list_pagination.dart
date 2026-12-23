import 'package:material_ui/material_ui.dart';

class EntityListPagination extends StatelessWidget {
  const EntityListPagination({
    super.key,
    required this.totalItems,
    required this.pageSize,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  final int totalItems;
  final int pageSize;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = totalItems == 0 ? 0 : currentPage * pageSize + 1;
    final end = ((currentPage + 1) * pageSize).clamp(0, totalItems);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;

        return Row(
          children: [
            Expanded(
              child: Text(
                'Showing $start–$end of $totalItems',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              onPressed: currentPage > 0
                  ? () => onPageChanged(currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            if (!compact) ..._buildPageButtons(),
            if (compact) Text('${currentPage + 1} / $totalPages'),
            IconButton(
              onPressed: currentPage < totalPages - 1
                  ? () => onPageChanged(currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildPageButtons() {
    final visiblePages = totalPages > 5 ? 5 : totalPages;

    return List.generate(visiblePages, (index) {
      final selected = index == currentPage;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SizedBox(
          width: 36,
          height: 36,
          child: selected
              ? FilledButton(
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => onPageChanged(index),
                  child: Text('${index + 1}'),
                )
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => onPageChanged(index),
                  child: Text('${index + 1}'),
                ),
        ),
      );
    });
  }
}
