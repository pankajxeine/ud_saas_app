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

  // Optional externally controlled initial/current selection.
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
    final key = _selectedKey;

    if (key != null) {
      for (final item in widget.items) {
        if (widget.keyBuilder(item) == key) {
          return item;
        }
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
  }

  @override
  void didUpdateWidget(covariant GenericMetadataEntityPage<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedKey != oldWidget.selectedKey &&
        widget.selectedKey != null) {
      _selectedKey = widget.selectedKey;
      _mode = EntityMode.view;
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

  Future<void> _save(T item, Map<String, dynamic> data) async {
    final selectedKey = widget.keyBuilder(item);

    await widget.onSave(item, data);

    if (!mounted || _selectedKey != selectedKey) return;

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
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 2, child: _buildList()),
              Expanded(flex: 3, child: _buildDetails()),
            ],
          );
        }

        final selected = _selectedItem;

        if (_showMobileDetails && selected != null) {
          return _buildDetails(item: selected, showBackButton: true);
        }

        return _buildList();
      },
    );
  }

  // Shared selection list for desktop and tablet.
  Widget _buildList() {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.onCreate != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create'),
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Mobile selection sheet.
  void _showSelectionSheet(T selected) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return EntitySelectionSheet<T>(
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
        );
      },
    );
  }

  // Selected item details and form.
  Widget _buildDetails({T? item, bool showBackButton = false}) {
    final selected = item ?? _selectedItem;

    if (selected == null) {
      return Center(
        child: Text('Select a ${widget.title.toLowerCase()} to view details.'),
      );
    }

    final theme = Theme.of(context);
    final isEditing = _mode == EntityMode.edit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              if (showBackButton)
                IconButton(
                  tooltip: 'Back to ${widget.title.toLowerCase()}',
                  onPressed: () {
                    setState(() {
                      _showMobileDetails = false;
                      _mode = EntityMode.view;
                    });
                  },
                  icon: const Icon(Icons.arrow_back),
                ),

              if (showBackButton && widget.items.length > 1)
                IconButton(
                  tooltip: 'Choose ${widget.title.toLowerCase()}',
                  onPressed: () => _showSelectionSheet(selected),
                  icon: const Icon(Icons.expand_more),
                ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing
                          ? 'Edit ${widget.formMeta.entityName}'
                          : widget.formMeta.entityName,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      widget.titleBuilder(selected),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              if (isEditing)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _mode = EntityMode.view;
                    });
                  },
                  child: const Text('Cancel'),
                )
              else
                IconButton.filledTonal(
                  tooltip: 'Edit',
                  onPressed: () => _startEditing(selected),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
        ),

        const Divider(height: 1),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AppReactiveForm(
              key: ValueKey('${widget.keyBuilder(selected)}-$_mode'),
              meta: widget.formMeta,
              mode: _mode,
              initialData: widget.formDataBuilder(selected),
              onSubmit: (data) => _save(selected, data),
            ),
          ),
        ),
      ],
    );
  }
}
