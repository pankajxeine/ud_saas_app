import 'package:flutter/material.dart';
import '../../forms/forms.dart';
import '../../forms/helper/entity_meta_helper.dart';
import '../../forms/models/entity_meta.dart';

class PageHeader extends StatefulWidget {
  final String title;
  final String? description;

  /// Leading icon, image, logo or any custom widget.
  final Widget? leading;

  /// Optional status such as Active, Inactive, Draft.
  final Widget? status;

  /// Additional information displayed below the description.
  final List<PageHeaderMetadata> metadata;

  /// Actions displayed on the right side.
  final List<Widget> actions;

  /// Optional custom trailing widget.
  final Widget? trailing;

  final EdgeInsetsGeometry padding;
  final double leadingSize;
  final bool compact;

  /// Metadata JSON used to build the optional inline edit form.
  final Map<String, dynamic>? formSchema;

  /// Initial values supplied to the inline edit form.
  final Map<String, dynamic>? initialData;

  /// Called with the edited values when Save is pressed.
  final Future<AppFormSubmitResult> Function(Map<String, dynamic> data)?
  onSubmit;

  /// Called when Cancel is pressed.
  final VoidCallback? onCancel;

  const PageHeader({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.status,
    this.metadata = const [],
    this.actions = const [],
    this.trailing,
    this.padding = const EdgeInsets.all(24),
    this.leadingSize = 112,
    this.compact = false,
    this.formSchema,
    this.initialData,
    this.onSubmit,
    this.onCancel,
  }) : assert(formSchema == null || onSubmit != null);

  @override
  State<PageHeader> createState() => _PageHeaderState();
}

class _PageHeaderState extends State<PageHeader> {
  bool _isEditing = false;
  EntityMeta? _formMeta;

  bool get _canEdit => widget.formSchema != null && widget.onSubmit != null;

  @override
  void initState() {
    super.initState();
    _updateFormMeta();
  }

  @override
  void didUpdateWidget(covariant PageHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.formSchema != widget.formSchema) _updateFormMeta();
    if (!_canEdit) _isEditing = false;
  }

  void _updateFormMeta() {
    _formMeta = widget.formSchema == null
        ? null
        : entityMetaFromJson(widget.formSchema!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: widget.compact ? const EdgeInsets.all(16) : widget.padding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;

              return isNarrow
                  ? _buildCompactLayout(context)
                  : _buildWideLayout(context);
            },
          ),
          if (_isEditing && _canEdit) ...[
            const SizedBox(height: 20),
            AppReactiveForm(
              meta: _formMeta!,
              mode: EntityMode.edit,
              initialData: widget.initialData,
              onSubmitResult: widget.onSubmit,
              onCancel: _cancelEditing,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.leading != null) ...[
          _buildLeading(),
          const SizedBox(width: 26),
        ],
        Expanded(child: _buildContent(context)),
        if (_hasActions) ...[const SizedBox(width: 16), _buildActions()],
      ],
    );
  }

  Widget _buildCompactLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.leading != null) ...[
              _buildLeading(size: widget.compact ? 64 : 80),
              const SizedBox(width: 16),
            ],
            Expanded(child: _buildContent(context)),
          ],
        ),
        if (_hasActions) ...[
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerRight, child: _buildActions()),
        ],
      ],
    );
  }

  Widget _buildLeading({double? size}) {
    final dimension = size ?? widget.leadingSize;

    return SizedBox(width: dimension, height: dimension, child: widget.leading);
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: widget.compact
              ? theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                )
              : theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
        ),

        if (widget.description != null && widget.description!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            widget.description!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],

        if (widget.status != null || widget.metadata.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.status != null) widget.status!,
              ...widget.metadata.map((item) => HeaderMetadataItem(item: item)),
            ],
          ),
        ],
      ],
    );
  }

  bool get _hasActions =>
      widget.trailing != null || widget.actions.isNotEmpty || _canEdit;

  Widget _buildActions() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.trailing != null) widget.trailing!,
        ...widget.actions,
        if (_canEdit && !_isEditing)
          OutlinedButton.icon(
            onPressed: () => setState(() => _isEditing = true),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit'),
          ),
      ],
    );
  }

  void _cancelEditing() {
    setState(() => _isEditing = false);
    widget.onCancel?.call();
  }
}

/// Metadata item displayed in the entity header.
class PageHeaderMetadata {
  final String label;
  final IconData? icon;
  final String? tooltip;
  final Widget? leading;
  final Color? color;

  const PageHeaderMetadata({
    required this.label,
    this.icon,
    this.tooltip,
    this.leading,
    this.color,
  });
}

class HeaderMetadataItem extends StatelessWidget {
  final PageHeaderMetadata item;

  const HeaderMetadataItem({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.leading != null) ...[
          item.leading!,
          const SizedBox(width: 7),
        ] else if (item.icon != null) ...[
          Icon(
            item.icon,
            size: 18,
            color: item.color ?? theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 7),
        ],
        Text(
          item.label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: item.color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    if (item.tooltip == null) return content;

    return Tooltip(message: item.tooltip!, child: content);
  }
}
