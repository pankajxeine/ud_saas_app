import 'package:material_ui/material_ui.dart';

class EntityListToolbar extends StatelessWidget {
  const EntityListToolbar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.searchHint,
    required this.activeFilterCount,
    required this.isGridView,
    this.onViewChanged,
    this.onOpenFilters,
    this.showSearch = true,
    this.showGrid = true,
    this.showFilters = true,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final String searchHint;
  final int activeFilterCount;
  final VoidCallback? onOpenFilters;
  final bool isGridView;
  final ValueChanged<bool>? onViewChanged;
  final bool showSearch;
  final bool showGrid;
  final bool showFilters;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showSearch) ...[
          Expanded(child: _buildSearchField(context)),
          const SizedBox(width: 12),
        ],
        if (showGrid && onViewChanged != null) ...[
          const SizedBox(width: 8),
          _buildViewToggle(context),
        ],
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 46,
      child: SearchBar(
        controller: searchController,
        onChanged: onSearchChanged,
        hintText: searchHint,
        leading: const Icon(Icons.search_rounded),
        trailing: [
          if (searchQuery.isNotEmpty)
            IconButton(
              onPressed: () {
                searchController.clear();
                onSearchChanged('');
              },
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Clear search',
            ),
          if (showFilters && onOpenFilters != null)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: IconButton(
                onPressed: onOpenFilters,
                tooltip: 'Filters',
                icon: Badge(
                  isLabelVisible: activeFilterCount > 0,
                  label: Text('$activeFilterCount'),
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
            ),
        ],
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(theme.colorScheme.surface),
        surfaceTintColor: WidgetStatePropertyAll(theme.colorScheme.surface),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        textStyle: WidgetStatePropertyAll(theme.textTheme.bodyMedium),
        hintStyle: WidgetStatePropertyAll(
          theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildViewButton(
            context,
            icon: Icons.grid_view_rounded,
            selected: isGridView,
            onPressed: () => onViewChanged?.call(true),
          ),
          _buildViewButton(
            context,
            icon: Icons.view_list_rounded,
            selected: !isGridView,
            onPressed: () => onViewChanged?.call(false),
          ),
        ],
      ),
    );
  }

  Widget _buildViewButton(
    BuildContext context, {
    required IconData icon,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);

    return IconButton(
      tooltip: selected ? 'Selected view' : 'Change view',
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? theme.colorScheme.primary
            : Colors.transparent,
        foregroundColor: selected ? Colors.white : theme.colorScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
