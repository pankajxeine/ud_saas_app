import 'package:flutter/material.dart';
import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/list/list.dart';
import 'package:ud_sass_app/core/widgets/list/entity_selection_sheet.dart';
import 'package:ud_sass_app/core/widgets/list/entity_selection_list.dart';

class GenericMetadataEntityPage<T> extends StatefulWidget {
  const GenericMetadataEntityPage({
    super.key,
    required this.title,
    required this.items,
    required this.formMeta,
    required this.keyBuilder,
    required this.titleBuilder,
    required this.formDataBuilder,
    required this.onSave,
    this.description,
    this.subtitleBuilder,
    this.descriptionBuilder,
    this.iconBuilder,
    this.iconColorBuilder,
    this.statusBuilder,
    this.metadataBuilder,
    this.stats = const [],
    this.onCreate,
    this.onSelected,
    this.onEdit,
    this.loading = false,
    this.error,
    this.onRetry,
    this.selectedKey,
  });

  final String title;
  final String? description;
  final List<T> items;
  final EntityMeta formMeta;

  final Object Function(T item) keyBuilder;
  final String Function(T item) titleBuilder;
  final String Function(T item)? subtitleBuilder;
  final String Function(T item)? descriptionBuilder;

  final IconData Function(T item)? iconBuilder;
  final Color Function(T item)? iconColorBuilder;
  final EntityStatus Function(T item)? statusBuilder;
  final List<EntityMetadata> Function(T item)? metadataBuilder;

  final Map<String, dynamic> Function(T item) formDataBuilder;
  final Future<void> Function(T item, Map<String, dynamic> data) onSave;

  final List<EntityStat> stats;

  final VoidCallback? onCreate;
  final ValueChanged<T>? onSelected;
  final ValueChanged<T>? onEdit;

  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  final Object? selectedKey;

  @override
  State<GenericMetadataEntityPage<T>> createState() =>
      _GenericMetadataEntityPageState<T>();
}

class _GenericMetadataEntityPageState<T>
    extends State<GenericMetadataEntityPage<T>> {
  Object? _selectedKey;

  EntityMode _mode = EntityMode.view;
  bool _showMobileDetails = false;

  T? get _selectedItem {
    if (_selectedKey == null) return null;

    for (final item in widget.items) {
      if (widget.keyBuilder(item) == _selectedKey) {
        return item;
      }
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _selectedKey =
        widget.selectedKey ??
        (widget.items.isNotEmpty
            ? widget.keyBuilder(widget.items.first)
            : null);
    _showMobileDetails = widget.selectedKey != null;
  }

  @override
  void didUpdateWidget(covariant GenericMetadataEntityPage<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedKey != oldWidget.selectedKey) {
      _selectedKey =
          widget.selectedKey ??
          (widget.items.isNotEmpty
              ? widget.keyBuilder(widget.items.first)
              : null);
      _mode = EntityMode.view;
      _showMobileDetails = widget.selectedKey != null;
    }

    if (widget.items != oldWidget.items) {
      final exists = widget.items.any(
        (item) => widget.keyBuilder(item) == _selectedKey,
      );

      if (!exists) {
        _selectedKey = widget.items.isEmpty
            ? null
            : widget.keyBuilder(widget.items.first);

        _mode = EntityMode.view;
        _showMobileDetails = false;
      }
    }
  }

  void _selectItem(T item) {
    setState(() {
      _selectedKey = widget.keyBuilder(item);
      _mode = EntityMode.view;
      _showMobileDetails = true;
    });

    widget.onSelected?.call(item);
  }

  void _startEditing(T item) {
    setState(() {
      _selectedKey = widget.keyBuilder(item);
      _mode = EntityMode.edit;
      _showMobileDetails = true;
    });

    widget.onEdit?.call(item);
  }

  void _cancelEditing() {
    setState(() {
      _mode = EntityMode.view;
    });
  }

  Future<void> _save(T item, Map<String, dynamic> data) async {
    final key = widget.keyBuilder(item);

    await widget.onSave(item, data);

    if (!mounted || _selectedKey != key) return;

    setState(() {
      _mode = EntityMode.view;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          return _buildDesktopLayout(context, constraints);
        }

        return _buildMobileLayout();
      },
    );
  }

  // ------------------------------------------------------------
  // Desktop layout
  // ------------------------------------------------------------

  Widget _buildDesktopLayout(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final listWidth = (width * 0.36).clamp(300.0, 420.0);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: listWidth, child: _buildListPanel()),
          const SizedBox(width: 20),
          Expanded(child: _buildDetailsPanel()),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // Mobile layout
  // ------------------------------------------------------------

  Widget _buildMobileLayout() {
    final selected = _selectedItem;

    if (_showMobileDetails && selected != null) {
      return _buildDetailsPanel(item: selected, isCompact: true);
    }

    return _buildListPanel();
  }

  // ------------------------------------------------------------
  // Entity list panel
  // ------------------------------------------------------------

  Widget _buildListPanel() {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildListHeader(context),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: EntitySelectionList<T>(
              items: widget.items,
              keyBuilder: widget.keyBuilder,
              selectedKey: _selectedKey,
              titleBuilder: widget.titleBuilder,
              subtitleBuilder: widget.subtitleBuilder,
              descriptionBuilder: widget.descriptionBuilder,
              iconBuilder: widget.iconBuilder,
              iconColorBuilder: widget.iconColorBuilder,
              statusBuilder: widget.statusBuilder,
              metadataBuilder: widget.metadataBuilder,
              onSelected: _selectItem,
              loading: widget.loading,
              error: widget.error,
              onRetry: widget.onRetry,
              headerTitle: widget.title,
              searchHint: 'Search ${widget.title.toLowerCase()}...',
              showHeader: false,
              showSearch: true,
              showItemCount: false,
              itemSpacing: 8,
              padding: const EdgeInsets.all(12),
            ),
          ),
          _buildListFooter(context),
        ],
      ),
    );
  }

  Widget _buildListHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  widget.items.isEmpty
                      ? Icons.folder_open_outlined
                      : Icons.widgets_outlined,
                  color: theme.colorScheme.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.items.length} ${widget.items.length == 1 ? 'item' : 'items'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onCreate != null)
                IconButton.filled(
                  tooltip: 'Create ${widget.formMeta.entityName}',
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add, size: 20),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 15,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Select an item to view its details',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // Details panel
  // ------------------------------------------------------------

  Widget _buildDetailsPanel({T? item, bool isCompact = false}) {
    final selected = item ?? _selectedItem;
    final theme = Theme.of(context);

    if (selected == null) {
      return _buildEmptyDetails(context);
    }

    final isEditing = _mode == EntityMode.edit;
    final title = widget.titleBuilder(selected);
    final subtitle = widget.subtitleBuilder?.call(selected);
    final icon = widget.iconBuilder?.call(selected) ?? Icons.widgets_outlined;
    final iconColor =
        widget.iconColorBuilder?.call(selected) ?? theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDetailsHeader(
            context,
            selected,
            title: title,
            subtitle: subtitle,
            icon: icon,
            iconColor: iconColor,
            isEditing: isEditing,
            isCompact: isCompact,
          ),

          Divider(height: 1, color: theme.colorScheme.outlineVariant),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isCompact ? 16 : 24),
              child: AppReactiveForm(
                key: ValueKey('${widget.keyBuilder(selected)}-$_mode'),
                meta: widget.formMeta,
                showBorder: false,
                mode: _mode,
                initialData: widget.formDataBuilder(selected),
                onSubmit: (data) => _save(selected, data),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsHeader(
    BuildContext context,
    T selected, {
    required String title,
    required String? subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isEditing,
    required bool isCompact,
  }) {
    final theme = Theme.of(context);

    if (isCompact) {
      return _buildMobileDetailsHeader(
        context,
        selected,
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: iconColor,
        isEditing: isEditing,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (isEditing)
            OutlinedButton.icon(
              onPressed: _cancelEditing,
              icon: const Icon(Icons.close, size: 17),
              label: const Text('Cancel'),
            )
          else
            FilledButton.tonalIcon(
              onPressed: () => _startEditing(selected),
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: const Text('Edit'),
            ),
        ],
      ),
    );
  }

  Widget _buildMobileDetailsHeader(
    BuildContext context,
    T selected, {
    required String title,
    required String? subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isEditing,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: widget.items.length > 1
                      ? 'Select another ${widget.formMeta.entityName}'
                      : title,
                  child: Material(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: widget.items.length > 1
                          ? _showSelectionSheet
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(icon, color: iconColor, size: 19),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    subtitle ?? widget.formMeta.entityName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.items.length > 1)
                              Icon(
                                Icons.unfold_more_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isEditing)
                IconButton(
                  tooltip: 'Cancel editing',
                  onPressed: _cancelEditing,
                  icon: const Icon(Icons.close),
                )
              else
                IconButton(
                  tooltip: 'Edit ${widget.formMeta.entityName}',
                  onPressed: () => _startEditing(selected),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: _buildModeBadge(context, isEditing),
          ),
        ],
      ),
    );
  }

  Widget _buildModeBadge(BuildContext context, bool isEditing) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isEditing
            ? theme.colorScheme.tertiaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isEditing ? 'EDITING' : 'DETAILS',
        style: theme.textTheme.labelSmall?.copyWith(
          color: isEditing
              ? theme.colorScheme.onTertiaryContainer
              : theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // Empty state
  // ------------------------------------------------------------

  Widget _buildEmptyDetails(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.touch_app_outlined,
                  size: 34,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Select a ${widget.formMeta.entityName}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose an item from the list to view its details and manage its information.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              if (widget.onCreate != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add),
                  label: Text('Create ${widget.formMeta.entityName}'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // Mobile entity selection sheet
  // ------------------------------------------------------------

  void _showSelectionSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.82,
            child: EntitySelectionSheet<T>(
              items: widget.items,
              keyBuilder: widget.keyBuilder,
              titleBuilder: widget.titleBuilder,
              subtitleBuilder: widget.subtitleBuilder,
              descriptionBuilder: widget.descriptionBuilder,
              iconBuilder: widget.iconBuilder,
              iconColorBuilder: widget.iconColorBuilder,
              statusBuilder: widget.statusBuilder,
              metadataBuilder: widget.metadataBuilder,
              selectedKey: _selectedKey,
              title: 'Select ${widget.formMeta.entityName}',
              searchHint: 'Search ${widget.title.toLowerCase()}...',
              onClose: () => Navigator.pop(sheetContext),
              onSelected: (item) {
                _selectItem(item);
                Navigator.pop(sheetContext);
              },
            ),
          ),
        );
      },
    );
  }
}
