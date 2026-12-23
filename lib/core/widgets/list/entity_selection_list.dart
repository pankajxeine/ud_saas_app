import 'package:material_ui/material_ui.dart';
import 'entity_model.dart';
import 'entity_card.dart';
import 'entity_list_content.dart';
import 'entity_list_toolbar.dart';

class EntitySelectionList<T> extends StatefulWidget {
  const EntitySelectionList({
    super.key,
    required this.items,
    required this.titleBuilder,
    required this.onSelected,
    required this.keyBuilder,
    this.selectedKey,
    this.subtitleBuilder,
    this.descriptionBuilder,
    this.iconBuilder,
    this.iconColorBuilder,
    this.statusBuilder,
    this.metadataBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
    this.customItemBuilder,
    this.initialSearchQuery = '',
    this.searchHint = 'Search...',
    this.emptyTitle = 'No items found',
    this.emptyMessage = 'Try changing your search.',
    this.loading = false,
    this.error,
    this.onRetry,
    this.padding = const EdgeInsets.all(16),
    this.itemSpacing = 6,
    this.showSearch = true,
    this.showHeader = true,
    this.headerTitle = 'Select item',
    this.showItemCount = true,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
  });

  final List<T> items;

  final Object Function(T item) keyBuilder;
  final Object? selectedKey;

  final String Function(T item) titleBuilder;
  final String Function(T item)? subtitleBuilder;
  final String Function(T item)? descriptionBuilder;

  final IconData Function(T item)? iconBuilder;
  final Color Function(T item)? iconColorBuilder;
  final EntityStatus Function(T item)? statusBuilder;
  final List<EntityMetadata> Function(T item)? metadataBuilder;

  final Widget Function(BuildContext context, T item)? leadingBuilder;
  final Widget Function(BuildContext context, T item)? trailingBuilder;

  /// Custom item UI. If null, the default EntityCard is used.
  final Widget Function(BuildContext context, T item)? customItemBuilder;

  final ValueChanged<T> onSelected;

  final String initialSearchQuery;
  final String searchHint;
  final String emptyTitle;
  final String emptyMessage;

  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  final EdgeInsetsGeometry padding;
  final double itemSpacing;

  final bool showSearch;
  final bool showHeader;
  final String headerTitle;
  final bool showItemCount;

  /// Optional selected item styling overrides.
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;

  @override
  State<EntitySelectionList<T>> createState() => _EntitySelectionListState<T>();
}

class _EntitySelectionListState<T> extends State<EntitySelectionList<T>> {
  late final TextEditingController _searchController;
  late String _searchQuery;
  Object? _hoveredKey;

  List<T> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return widget.items;

    return widget.items.where((item) {
      final title = widget.titleBuilder(item).toLowerCase();
      final subtitle = widget.subtitleBuilder?.call(item).toLowerCase() ?? '';
      final description =
          widget.descriptionBuilder?.call(item).toLowerCase() ?? '';

      return title.contains(query) ||
          subtitle.contains(query) ||
          description.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _searchQuery = widget.initialSearchQuery;
    _searchController = TextEditingController(text: _searchQuery);
  }

  @override
  void didUpdateWidget(covariant EntitySelectionList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialSearchQuery != widget.initialSearchQuery) {
      _searchQuery = widget.initialSearchQuery;
      _searchController.text = _searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredItems = _filteredItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.headerTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.showItemCount)
                  Text(
                    '${filteredItems.length} items',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),

        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 16, 12),
            child: EntityListToolbar(
              searchController: _searchController,
              searchQuery: _searchQuery,
              onSearchChanged: _onSearchChanged,
              searchHint: widget.searchHint,
              activeFilterCount: 0,
              isGridView: false,
              showSearch: true,
              showGrid: false,
              showFilters: false,
            ),
          ),

        // if (widget.showHeader || widget.showSearch)
        //   Divider(height: 1, color: theme.colorScheme.outlineVariant),
        Expanded(
          child: Padding(
            padding: widget.padding,
            child: EntityListContent<T>(
              items: filteredItems,
              isEmpty: filteredItems.isEmpty,
              loading: widget.loading,
              error: widget.error,
              onRetry: widget.onRetry,
              emptyTitle: widget.emptyTitle,
              emptyMessage: widget.emptyMessage,
              isGridView: false,
              showGrid: false,
              listItemSpacing: widget.itemSpacing,
              itemBuilder: (context, item, index) {
                return _buildSelectionItem(context, item);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionItem(BuildContext context, T item) {
    final theme = Theme.of(context);
    final key = widget.keyBuilder(item);

    final isSelected = key == widget.selectedKey;
    final isHovered = key == _hoveredKey;
    final isEmphasized = isSelected || isHovered;
    final primary = theme.colorScheme.primary;

    final card =
        widget.customItemBuilder?.call(context, item) ??
        _buildDefaultCard(
          context,
          item,
          isSelected,
          isEmphasized: isEmphasized,
        );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onHover: (hovering) {
          if (hovering && _hoveredKey != key) {
            _updateHoveredKey(key);
          } else if (!hovering && _hoveredKey == key) {
            _updateHoveredKey(null);
          }
        },
        onTap: () => widget.onSelected(item),
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected
                ? widget.selectedBackgroundColor ??
                      primary.withValues(alpha: 0.10)
                : isHovered
                ? primary.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? widget.selectedBorderColor ?? primary
                  : isHovered
                  ? primary
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: card,
          ),
        ),
      ),
    );
  }

  void _updateHoveredKey(Object? key) {
    if (_hoveredKey == key) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hoveredKey == key) return;
      setState(() => _hoveredKey = key);
    });
  }

  Widget _buildDefaultCard(
    BuildContext context,
    T item,
    bool isSelected, {
    required bool isEmphasized,
  }) {
    return EntityCard<T>(
      item: item,
      title: widget.titleBuilder(item),
      titleColor: isEmphasized ? Theme.of(context).colorScheme.primary : null,
      titleFontWeight: isEmphasized ? FontWeight.w700 : null,
      subtitle: widget.subtitleBuilder?.call(item),
      description: widget.descriptionBuilder?.call(item),
      icon: widget.iconBuilder?.call(item) ?? Icons.widgets_outlined,
      iconColor: widget.iconColorBuilder?.call(item),
      status: widget.statusBuilder?.call(item),
      metadata: widget.metadataBuilder?.call(item) ?? [],
      leading: widget.leadingBuilder?.call(context, item),
      trailing: _buildTrailing(context, item, isSelected),
      layout: EntityCardLayout.list,
    );
  }

  Widget _buildTrailing(BuildContext context, T item, bool isSelected) {
    if (isSelected) {
      return Icon(
        Icons.check_circle,
        color: Theme.of(context).colorScheme.primary,
      );
    }

    return widget.trailingBuilder?.call(context, item) ??
        const Icon(Icons.chevron_right, size: 20);
  }
}
