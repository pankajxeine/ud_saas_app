import 'package:flutter/material.dart';

import '../components/app_filter_sheet.dart';
import 'entity_card.dart';
import 'entity_list_content.dart';
import 'entity_list_filter_panel.dart';
import 'entity_list_header.dart';
import 'entity_list_main_content.dart';
import 'entity_list_pagination.dart';
import 'entity_list_toolbar.dart';
import 'entity_model.dart';

/// Configurable entity list page composed from reusable list widgets.
class EntityListPage<T> extends StatefulWidget {
  final String title;
  final String? description;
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
  final Widget? errorWidget;
  final Widget Function(
    BuildContext context,
    String query,
    VoidCallback onClear,
  )?
  searchEmptyBuilder;

  final Widget? extraFilters;
  final VoidCallback? onClearFilters;
  final int appliedFilterCount;

  final List<EntityStat> stats;
  final String createButtonLabel;
  final String searchHint;
  final List<Widget> headerActions;

  final bool showSearch;
  final bool showFilters;
  final bool showHeader;
  final bool showStatusFilter;
  final bool showStatistics;
  final bool showGrid;
  final bool showPagination;

  final int pageSize;
  final double gridItemHeight;
  final double listItemHeight;
  final int maxGridColumns;

  final double filterSheetWidth;
  final double filterSheetMobileHeight;

  final Widget? emptyWidget;
  final EdgeInsetsGeometry padding;

  /// Wraps the toolbar, results, and pagination section.
  ///
  /// Defaults to the page's outlined card. Return the child unchanged to omit it.
  final Widget Function(BuildContext context, Widget child)?
  contentWrapperBuilder;

  const EntityListPage({
    super.key,
    required this.title,
    required this.items,
    required this.titleBuilder,
    this.description,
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
    this.errorWidget,
    this.searchEmptyBuilder,
    this.extraFilters,
    this.onClearFilters,
    this.appliedFilterCount = 0,
    this.stats = const [],
    this.createButtonLabel = 'Create',
    this.searchHint = 'Search...',
    this.headerActions = const [],
    this.showSearch = true,
    this.showFilters = true,
    this.showHeader = true,
    this.showStatusFilter = true,
    this.showStatistics = true,
    this.showGrid = true,
    this.showPagination = true,
    this.pageSize = 12,
    this.gridItemHeight = 140,
    this.listItemHeight = 140,
    this.maxGridColumns = 4,
    this.filterSheetWidth = 360,
    this.filterSheetMobileHeight = 0.82,
    this.emptyWidget,
    this.padding = const EdgeInsets.only(
      top: 0,
      left: 16,
      right: 16,
      bottom: 12,
    ),
    this.contentWrapperBuilder,
  });

  @override
  State<EntityListPage<T>> createState() => _EntityListPageState<T>();
}

class _EntityListPageState<T> extends State<EntityListPage<T>> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  EntityStatusFilter _statusFilter = EntityStatusFilter.all;
  EntityStatusFilter _draftStatusFilter = EntityStatusFilter.all;
  bool _filterOpen = false;
  bool _isGridView = true;
  int _currentPage = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<T> get filteredItems {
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

  List<T> get paginatedItems {
    final filtered = filteredItems;
    if (!widget.showPagination || widget.pageSize <= 0) return filtered;

    final start = _currentPage * widget.pageSize;
    if (start >= filtered.length) return [];

    final end = (start + widget.pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  int get totalPages {
    if (!widget.showPagination || widget.pageSize <= 0) return 1;
    final count = filteredItems.length;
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

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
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
    if (page < 0 || page >= totalPages) return;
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
      mainContent: _buildMainContent(context),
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

  Widget _buildMainContent(BuildContext context) {
    final theme = Theme.of(context);
    final showPagination =
        !widget.loading &&
        widget.error == null &&
        widget.showPagination &&
        filteredItems.isNotEmpty;
    final mainContent = EntityListMainContent(
      toolbar: EntityListToolbar(
        searchController: _searchController,
        searchQuery: _searchQuery,
        onSearchChanged: _onSearchChanged,
        searchHint: widget.searchHint,
        activeFilterCount: _activeFilterCount,
        onOpenFilters: _openFilterSheet,
        isGridView: _isGridView,
        onViewChanged: (value) {
          setState(() => _isGridView = value);
        },
        showSearch: widget.showSearch,
        showGrid: widget.showGrid,
        showFilters: widget.showFilters,
      ),
      content: EntityListContent<T>(
        items: paginatedItems,
        isEmpty: filteredItems.isEmpty,
        itemBuilder: (context, item, layout) =>
            _buildEntityCard(context, item, layout: layout),
        loading: widget.loading,
        error: widget.error,
        onRetry: widget.onRetry,
        emptyWidget: _searchQuery.trim().isNotEmpty
            ? widget.searchEmptyBuilder?.call(
                    context,
                    _searchQuery,
                    _clearSearch,
                  ) ??
                  widget.emptyWidget
            : widget.emptyWidget,
        errorWidget: widget.errorWidget,
        emptyTitle: _searchQuery.isEmpty
            ? 'No items found'
            : 'No matching items',
        emptyMessage: _searchQuery.isEmpty
            ? 'Create your first item to get started.'
            : 'Try changing your search or filters.',
        onCreate: widget.onCreate,
        createButtonLabel: widget.createButtonLabel,
        isGridView: _isGridView,
        showGrid: widget.showGrid,
        maxGridColumns: widget.maxGridColumns,
        gridItemHeight: widget.gridItemHeight,
      ),
      pagination: showPagination
          ? EntityListPagination(
              totalItems: filteredItems.length,
              pageSize: widget.pageSize,
              currentPage: _currentPage,
              totalPages: totalPages,
              onPageChanged: _goToPage,
            )
          : null,
    );
    final content =
        widget.contentWrapperBuilder?.call(context, mainContent) ??
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: mainContent,
        );

    return SafeArea(
      child: Padding(
        padding: widget.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showHeader)
              EntityListHeader(
                title: widget.title,
                description: widget.description,
                createButtonLabel: widget.createButtonLabel,
                onCreate: widget.onCreate,
                actions: widget.headerActions,
              ),
            if (widget.showStatistics && widget.stats.isNotEmpty) ...[
              const SizedBox(height: 12),
              EntityListStatistics(stats: widget.stats),
            ],
            if (widget.showHeader ||
                (widget.showStatistics && widget.stats.isNotEmpty))
              const SizedBox(height: 24),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _buildEntityCard(
    BuildContext context,
    T item, {
    required EntityCardLayout layout,
  }) {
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
      layout: layout,
      onTap: widget.onTap == null ? null : () => widget.onTap!(item),
      onEdit: widget.onEdit == null ? null : () => widget.onEdit!(item),
      onDelete: widget.onDelete == null ? null : () => widget.onDelete!(item),
    );
  }
}
