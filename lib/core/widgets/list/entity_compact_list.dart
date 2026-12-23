import 'package:material_ui/material_ui.dart';

import '../components/app_filter_sheet.dart';
import 'entity_card.dart';
import 'entity_list_content.dart';
import 'entity_list_filter_panel.dart';
import 'entity_list_main_content.dart';
import 'entity_list_pagination.dart';
import 'entity_list_toolbar.dart';
import 'entity_model.dart';

class EntityCompactList<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T item) titleBuilder;
  final String Function(T item)? subtitleBuilder;
  final String Function(T item)? descriptionBuilder;
  final IconData Function(T item)? iconBuilder;
  final Color Function(T item)? iconColorBuilder;
  final EntityStatus Function(T item)? statusBuilder;
  final List<EntityMetadata> Function(T item)? metadataBuilder;
  final Widget Function(BuildContext context, T item)? leadingBuilder;
  final Widget Function(BuildContext context, T item)? customItemBuilder;
  final Widget Function(BuildContext context, T item)? trailingBuilder;

  final VoidCallback? onCreate;
  final void Function(T item)? onTap;
  final void Function(T item)? onEdit;
  final void Function(T item)? onDelete;

  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  final Widget? extraFilters;
  final VoidCallback? onClearFilters;
  final int appliedFilterCount;

  final String createButtonLabel;
  final String searchHint;
  final bool showSearch;
  final bool showStatusFilter;
  final bool showPagination;
  final int pageSize;
  final double filterSheetWidth;
  final double filterSheetMobileHeight;
  final double listItemSpacing;
  final Widget? emptyWidget;
  final EdgeInsetsGeometry padding;

  const EntityCompactList({
    super.key,
    required this.items,
    required this.titleBuilder,
    this.subtitleBuilder,
    this.descriptionBuilder,
    this.iconBuilder,
    this.iconColorBuilder,
    this.statusBuilder,
    this.metadataBuilder,
    this.leadingBuilder,
    this.customItemBuilder,
    this.trailingBuilder,
    this.onCreate,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.loading = false,
    this.error,
    this.onRetry,
    this.extraFilters,
    this.onClearFilters,
    this.appliedFilterCount = 0,
    this.createButtonLabel = 'Create',
    this.searchHint = 'Search...',
    this.showSearch = true,
    this.showStatusFilter = true,
    this.showPagination = true,
    this.pageSize = 12,
    this.filterSheetWidth = 360,
    this.filterSheetMobileHeight = 0.82,
    this.listItemSpacing = 10,
    this.emptyWidget,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  State<EntityCompactList<T>> createState() => _EntityCompactListState<T>();
}

class _EntityCompactListState<T> extends State<EntityCompactList<T>> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  EntityStatusFilter _statusFilter = EntityStatusFilter.all;
  EntityStatusFilter _draftStatusFilter = EntityStatusFilter.all;
  bool _filterOpen = false;
  int _currentPage = 0;

  @override
  void didUpdateWidget(covariant EntityCompactList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _currentPage = 0;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<T> get _filteredItems {
    final query = _searchQuery.toLowerCase().trim();

    return widget.items.where((item) {
      final title = widget.titleBuilder(item).toLowerCase();
      final subtitle = widget.subtitleBuilder?.call(item).toLowerCase() ?? '';
      final description =
          widget.descriptionBuilder?.call(item).toLowerCase() ?? '';

      final matchesSearch =
          query.isEmpty ||
          title.contains(query) ||
          subtitle.contains(query) ||
          description.contains(query);

      final status = widget.statusBuilder?.call(item);
      final matchesStatus = switch (_statusFilter) {
        EntityStatusFilter.all => true,
        EntityStatusFilter.active => status == EntityStatus.active,
        EntityStatusFilter.inactive => status == EntityStatus.inactive,
      };

      return matchesSearch && matchesStatus;
    }).toList();
  }

  List<T> get _paginatedItems {
    final filtered = _filteredItems;
    if (!widget.showPagination || widget.pageSize <= 0) return filtered;

    final start = _currentPage * widget.pageSize;
    if (start >= filtered.length) return [];

    final end = (start + widget.pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  int get _totalPages {
    if (!widget.showPagination || widget.pageSize <= 0) return 1;
    final count = _filteredItems.length;
    if (count == 0) return 1;
    return (count / widget.pageSize).ceil();
  }

  int get _activeFilterCount {
    var count = widget.appliedFilterCount;
    if (widget.showStatusFilter && _statusFilter != EntityStatusFilter.all) {
      count++;
    }
    return count;
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 0;
    });
  }

  void _openFilterSheet() {
    setState(() {
      _filterOpen = !_filterOpen;
      if (_filterOpen) _draftStatusFilter = _statusFilter;
    });
  }

  void _applyFilters() {
    setState(() {
      _statusFilter = _draftStatusFilter;
      _currentPage = 0;
      _filterOpen = false;
    });
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = EntityStatusFilter.all;
      _draftStatusFilter = EntityStatusFilter.all;
      _currentPage = 0;
    });
    widget.onClearFilters?.call();
  }

  void _goToPage(int page) {
    if (page < 0 || page >= _totalPages) return;
    setState(() => _currentPage = page);
  }

  @override
  Widget build(BuildContext context) {
    return AppFilterSheet(
      open: _filterOpen,
      onClose: () => setState(() => _filterOpen = false),
      title: 'Filters',
      presentation: AppFilterPresentation.auto,
      mode: AppFilterSheetMode.auto,
      width: widget.filterSheetWidth,
      mobileHeightFactor: widget.filterSheetMobileHeight,
      desktopBreakpoint: 1024,
      mobileBreakpoint: 600,
      mainContent: _buildMainContent(),
      child: EntityListFilterPanel(
        statusFilter: _draftStatusFilter,
        onStatusFilterChanged: (value) {
          setState(() => _draftStatusFilter = value);
        },
        onClear: _clearFilters,
        onApply: _applyFilters,
        showStatusFilter: widget.showStatusFilter,
        extraFilters: widget.extraFilters,
      ),
    );
  }

  Widget _buildMainContent() {
    final filteredItems = _filteredItems;
    final showPagination =
        !widget.loading &&
        widget.error == null &&
        widget.showPagination &&
        filteredItems.isNotEmpty;

    return EntityListMainContent(
      padding: widget.padding,
      toolbar: EntityListToolbar(
        searchController: _searchController,
        searchQuery: _searchQuery,
        onSearchChanged: _onSearchChanged,
        searchHint: widget.searchHint,
        activeFilterCount: _activeFilterCount,
        onOpenFilters: _openFilterSheet,
        isGridView: false,
        showSearch: widget.showSearch,
        showGrid: false,
      ),
      content: EntityListContent<T>(
        items: _paginatedItems,
        isEmpty: filteredItems.isEmpty,
        itemBuilder: (context, item, _) => _buildEntityCard(context, item),
        loading: widget.loading,
        error: widget.error,
        onRetry: widget.onRetry,
        emptyWidget: widget.emptyWidget,
        emptyTitle: _searchQuery.isEmpty
            ? 'No items found'
            : 'No matching items',
        emptyMessage: _searchQuery.isEmpty
            ? 'Create your first item to get started.'
            : 'Try changing your search or filters.',
        onCreate: widget.onCreate,
        createButtonLabel: widget.createButtonLabel,
        isGridView: false,
        showGrid: false,
        listItemSpacing: widget.listItemSpacing,
      ),
      pagination: showPagination
          ? EntityListPagination(
              totalItems: filteredItems.length,
              pageSize: widget.pageSize,
              currentPage: _currentPage,
              totalPages: _totalPages,
              onPageChanged: _goToPage,
            )
          : null,
    );
  }

  Widget _buildEntityCard(BuildContext context, T item) {
    if (widget.customItemBuilder != null) {
      return widget.customItemBuilder!(context, item);
    }

    return EntityCard<T>(
      item: item,
      title: widget.titleBuilder(item),
      subtitle: widget.subtitleBuilder?.call(item),
      description: widget.descriptionBuilder?.call(item),
      icon: widget.iconBuilder?.call(item) ?? Icons.widgets_outlined,
      iconColor: widget.iconColorBuilder?.call(item),
      status: widget.statusBuilder?.call(item),
      metadata: widget.metadataBuilder?.call(item) ?? [],
      leading: widget.leadingBuilder?.call(context, item),
      trailing: widget.trailingBuilder?.call(context, item),
      layout: EntityCardLayout.list,
      onTap: widget.onTap == null ? null : () => widget.onTap!(item),
      onEdit: widget.onEdit == null ? null : () => widget.onEdit!(item),
      onDelete: widget.onDelete == null ? null : () => widget.onDelete!(item),
    );
  }
}
