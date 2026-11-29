import 'package:flutter/material.dart';

import 'entity_card.dart';
import 'stat_card.dart';
import 'entity_model.dart';
import '../components/app_filter_sheet.dart';

/// Generic reusable entity catalog page.
///
/// Supports:
/// - Applications
/// - Categories
/// - Modules
/// - Features
/// - Navigation
/// - Tenants
/// - Users
/// - Any other entity
///
/// UI:
/// - Responsive statistics grid
/// - Search toolbar
/// - Filter sheet
/// - Grid / List view toggle
/// - Responsive cards
/// - Pagination
/// - Loading / Error / Empty states
class EntityListPage<T> extends StatefulWidget {
  // ---------------------------------------------------------
  // PAGE
  // ---------------------------------------------------------

  final String title;
  final String? description;

  final List<T> items;

  // ---------------------------------------------------------
  // ENTITY BUILDERS
  // ---------------------------------------------------------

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

  // ---------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------

  final VoidCallback? onCreate;

  final void Function(T item)? onTap;

  final void Function(T item)? onEdit;

  final void Function(T item)? onDelete;

  // ---------------------------------------------------------
  // STATE
  // ---------------------------------------------------------

  final bool loading;

  final String? error;

  final VoidCallback? onRetry;

  // ---------------------------------------------------------
  // FILTERS
  // ---------------------------------------------------------

  /// Additional entity-specific filters.
  ///
  /// These are rendered inside AppFilterSheet instead
  /// of the main toolbar.
  final Widget? extraFilters;

  /// Called when the user presses Reset.
  ///
  /// Use this to reset category/module/custom filters
  /// maintained by the parent BLoC.
  final VoidCallback? onClearFilters;

  /// Number of externally applied filters.
  ///
  /// Used for the filter badge.
  final int appliedFilterCount;

  // ---------------------------------------------------------
  // STATISTICS
  // ---------------------------------------------------------

  final List<EntityStat> stats;

  // ---------------------------------------------------------
  // LABELS
  // ---------------------------------------------------------

  final String createButtonLabel;

  final String searchHint;

  // ---------------------------------------------------------
  // FEATURES
  // ---------------------------------------------------------

  final bool showSearch;

  final bool showStatusFilter;

  final bool showStatistics;

  /// Enables Grid/List switching.
  ///
  /// false means the page renders a list only.
  final bool showGrid;

  final bool showPagination;

  final int pageSize;

  /// Grid card height.
  final double gridItemHeight;

  /// List card height.
  final double listItemHeight;

  /// Maximum grid columns.
  final int maxGridColumns;

  // ---------------------------------------------------------
  // FILTER SHEET
  // ---------------------------------------------------------

  final double filterSheetWidth;

  final double filterSheetMobileHeight;

  // ---------------------------------------------------------
  // UI
  // ---------------------------------------------------------

  final Widget? emptyWidget;

  final EdgeInsetsGeometry padding;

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
    this.extraFilters,
    this.onClearFilters,
    this.appliedFilterCount = 0,
    this.stats = const [],
    this.createButtonLabel = 'Create',
    this.searchHint = 'Search...',
    this.showSearch = true,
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
    this.padding = const EdgeInsets.all(24),
  });

  @override
  State<EntityListPage<T>> createState() => _EntityListPageState<T>();
}

class _EntityListPageState<T> extends State<EntityListPage<T>> {
  // ---------------------------------------------------------
  // CONTROLLERS
  // ---------------------------------------------------------

  final TextEditingController _searchController = TextEditingController();

  // ---------------------------------------------------------
  // STATE
  // ---------------------------------------------------------

  String _searchQuery = '';

  EntityStatusFilter _statusFilter = EntityStatusFilter.all;

  EntityStatusFilter _draftStatusFilter = EntityStatusFilter.all;

  bool _filterOpen = false;

  bool _isGridView = true;

  int _currentPage = 0;

  // ---------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // FILTERING
  // ---------------------------------------------------------

  List<T> get filteredItems {
    final query = _searchQuery.toLowerCase().trim();

    return widget.items.where((item) {
      final title = widget.titleBuilder(item).toLowerCase();

      final subtitle = widget.subtitleBuilder?.call(item)?.toLowerCase() ?? '';

      final description =
          widget.descriptionBuilder?.call(item)?.toLowerCase() ?? '';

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

  // ---------------------------------------------------------
  // PAGINATION
  // ---------------------------------------------------------

  List<T> get paginatedItems {
    final filtered = filteredItems;

    if (!widget.showPagination || widget.pageSize <= 0) {
      return filtered;
    }

    final start = _currentPage * widget.pageSize;

    if (start >= filtered.length) {
      return [];
    }

    final end = (start + widget.pageSize).clamp(0, filtered.length);

    return filtered.sublist(start, end);
  }

  int get totalPages {
    if (!widget.showPagination || widget.pageSize <= 0) {
      return 1;
    }

    final count = filteredItems.length;

    if (count == 0) return 1;

    return (count / widget.pageSize).ceil();
  }

  // ---------------------------------------------------------
  // FILTER COUNTS
  // ---------------------------------------------------------

  int get _activeFilterCount {
    var count = widget.appliedFilterCount;

    if (widget.showStatusFilter && _statusFilter != EntityStatusFilter.all) {
      count++;
    }

    return count;
  }

  // ---------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 0;
    });
  }

  void _openFilterSheet() {
    setState(() {
      _draftStatusFilter = _statusFilter;
      _filterOpen = true;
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

    setState(() {
      _currentPage = page;
    });
  }

  // ---------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AppFilterSheet(
      open: _filterOpen,
      onClose: () {
        setState(() {
          _filterOpen = false;
        });
      },
      title: 'Filters',
      presentation: AppFilterPresentation.overlay,
      mode: AppFilterSheetMode.auto,
      width: widget.filterSheetWidth,
      mobileHeightFactor: widget.filterSheetMobileHeight,
      mainContent: _buildMainContent(context),
      child: _buildFilterContent(context),
    );
  }

  // ---------------------------------------------------------
  // MAIN PAGE CONTENT
  // ---------------------------------------------------------

  Widget _buildMainContent(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: widget.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header outside card
            _buildPageHeader(context),

            // Statistics outside card
            if (widget.showStatistics && widget.stats.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildStatistics(context),
            ],

            const SizedBox(height: 24),

            // Main content card
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildToolbar(context),

                      const SizedBox(height: 20),

                      Expanded(child: _buildContent(context)),

                      if (!widget.loading &&
                          widget.error == null &&
                          widget.showPagination &&
                          filteredItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildPagination(context),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ---------------------------------------------------------
  // PAGE HEADER
  // ---------------------------------------------------------

  Widget _buildPageHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              if (widget.description != null) ...[
                const SizedBox(height: 6),
                Text(
                  widget.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),

        if (widget.onCreate != null) ...[
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: widget.onCreate,
            icon: const Icon(Icons.add_rounded),
            label: Text(widget.createButtonLabel),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------
  // STATISTICS
  // ---------------------------------------------------------

  Widget _buildStatistics(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.stats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return _buildStatChip(context, widget.stats[index]);
        },
      ),
    );
  }

  Widget _buildStatChip(BuildContext context, EntityStat stat) {
    final theme = Theme.of(context);
    final statColor = stat.color ?? theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: stat.color?.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statColor.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, size: 15, color: stat.color),
          const SizedBox(width: 6),
          Text(
            stat.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${stat.value}',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: stat.color,
            ),
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------------------
  // TOOLBAR
  // ---------------------------------------------------------

  Widget _buildToolbar(BuildContext context) {
    return Row(
      children: [
        if (widget.showSearch) ...[
          Expanded(child: _buildSearchField(context)),
          const SizedBox(width: 12),
        ],
        if (widget.showGrid) ...[
          const SizedBox(width: 8),
          _buildViewToggle(context),
        ],
      ],
    );
  }

  // ---------------------------------------------------------
  // SEARCH
  // ---------------------------------------------------------

  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 46,
      child: SearchBar(
        controller: _searchController,
        onChanged: _onSearchChanged,
        hintText: widget.searchHint,
        leading: const Icon(Icons.search_rounded),
        trailing: [
          if (_searchQuery.isNotEmpty)
            IconButton(
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Clear search',
            ),

          // Filter button
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: IconButton(
              onPressed: _openFilterSheet,
              tooltip: 'Filters',
              icon: Badge(
                isLabelVisible: _activeFilterCount > 0,
                label: Text('$_activeFilterCount'),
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
  // ---------------------------------------------------------
  // GRID / LIST TOGGLE
  // ---------------------------------------------------------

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
          _viewButton(
            context,
            icon: Icons.grid_view_rounded,
            selected: _isGridView,
            onPressed: () {
              setState(() {
                _isGridView = true;
              });
            },
          ),

          _viewButton(
            context,
            icon: Icons.view_list_rounded,
            selected: !_isGridView,
            onPressed: () {
              setState(() {
                _isGridView = false;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _viewButton(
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

  // ---------------------------------------------------------
  // FILTER SHEET CONTENT
  // ---------------------------------------------------------

  Widget _buildFilterContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showStatusFilter) ...[
                  _buildFilterSectionTitle(context, 'Status'),
                  const SizedBox(height: 12),
                  _buildStatusOption(
                    label: 'All',
                    value: EntityStatusFilter.all,
                  ),
                  _buildStatusOption(
                    label: 'Active',
                    value: EntityStatusFilter.active,
                  ),
                  _buildStatusOption(
                    label: 'Inactive',
                    value: EntityStatusFilter.inactive,
                  ),
                ],

                if (widget.extraFilters != null) ...[
                  if (widget.showStatusFilter) const SizedBox(height: 24),
                  widget.extraFilters!,
                ],
              ],
            ),
          ),
        ),

        const Divider(),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _clearFilters,
                child: const Text('Reset'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _applyFilters,
                child: const Text('Apply filters'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _buildStatusOption({
    required String label,
    required EntityStatusFilter value,
  }) {
    return RadioListTile<EntityStatusFilter>(
      value: value,
      groupValue: _draftStatusFilter,
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _draftStatusFilter = value;
        });
      },
      title: Text(label),
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  // ---------------------------------------------------------
  // CONTENT
  // ---------------------------------------------------------

  Widget _buildContent(BuildContext context) {
    if (widget.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.error != null) {
      return ErrorState(message: widget.error!, onRetry: widget.onRetry);
    }

    if (filteredItems.isEmpty) {
      return widget.emptyWidget ??
          EmptyState(
            title: _searchQuery.isEmpty
                ? 'No items found'
                : 'No matching items',
            message: _searchQuery.isEmpty
                ? 'Create your first item to get started.'
                : 'Try changing your search or filters.',
            onCreate: widget.onCreate,
            createButtonLabel: widget.createButtonLabel,
          );
    }

    return _buildEntityGrid(context);
  }

  // ---------------------------------------------------------
  // ENTITY GRID / LIST
  // ---------------------------------------------------------

  Widget _buildEntityGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useGrid = _isGridView && widget.showGrid;

        if (useGrid) {
          return _buildGridView(constraints.maxWidth);
        }

        return _buildListView();
      },
    );
  }

  Widget _buildGridView(double width) {
    final columns = _calculateColumns(width);

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: paginatedItems.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: widget.gridItemHeight,
      ),
      itemBuilder: (context, index) {
        final item = paginatedItems[index];

        return _buildEntityCard(context, item, layout: EntityCardLayout.grid);
      },
    );
  }

  Widget _buildListView() {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: paginatedItems.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = paginatedItems[index];

        return _buildEntityCard(context, item, layout: EntityCardLayout.list);
      },
    );
  }

  Widget _buildEntityCard(
    BuildContext context,
    T item, {
    required EntityCardLayout layout,
  }) {
    if (widget.customItemBuilder != null) {
      // Custom builders are responsible for their own layout.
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

  int _calculateColumns(double width) {
    final maxColumns = widget.maxGridColumns.clamp(1, 6);

    if (width >= 1500) {
      return maxColumns;
    }

    if (width >= 1150) {
      return maxColumns.clamp(1, 3);
    }

    if (width >= 800) {
      return maxColumns.clamp(1, 2);
    }

    return 1;
  }

  // ---------------------------------------------------------
  // PAGINATION
  // ---------------------------------------------------------

  Widget _buildPagination(BuildContext context) {
    final theme = Theme.of(context);

    final total = filteredItems.length;

    final start = total == 0 ? 0 : _currentPage * widget.pageSize + 1;

    final end = ((_currentPage + 1) * widget.pageSize).clamp(0, total);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;

        return Row(
          children: [
            Expanded(
              child: Text(
                'Showing $start–$end of $total',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),

            IconButton(
              onPressed: _currentPage > 0
                  ? () => _goToPage(_currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),

            if (!compact) ..._buildPageButtons(),

            if (compact) Text('${_currentPage + 1} / $totalPages'),

            IconButton(
              onPressed: _currentPage < totalPages - 1
                  ? () => _goToPage(_currentPage + 1)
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
      final page = index;

      final selected = page == _currentPage;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SizedBox(
          width: 36,
          height: 36,
          child: selected
              ? FilledButton(
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => _goToPage(page),
                  child: Text('${page + 1}'),
                )
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => _goToPage(page),
                  child: Text('${page + 1}'),
                ),
        ),
      );
    });
  }
}
