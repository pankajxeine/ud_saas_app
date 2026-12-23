import 'package:material_ui/material_ui.dart';
import '../common/responsive_dropdown.dart';

class PageHeader<T> extends StatelessWidget {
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

  /// Optional responsive selector displayed in place of the title.
  final List<DropdownMenuItem<T>>? selectorItems;
  final T? selectedValue;
  final ValueChanged<T?>? onSelectionChanged;
  final String? selectorTitle;
  final String? selectorDescription;

  final EdgeInsetsGeometry padding;
  final double leadingSize;
  final bool compact;

  const PageHeader({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.status,
    this.metadata = const [],
    this.actions = const [],
    this.trailing,
    this.selectorItems,
    this.selectedValue,
    this.onSelectionChanged,
    this.selectorTitle,
    this.selectorDescription,
    this.padding = const EdgeInsets.all(24),
    this.leadingSize = 112,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: compact ? const EdgeInsets.all(16) : padding,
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
        ],
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[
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
            if (leading != null) ...[
              _buildLeading(size: compact ? 64 : 80),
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
    final dimension = size ?? leadingSize;

    return SizedBox(width: dimension, height: dimension, child: leading);
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_hasSelector)
          ResponsiveDropdown<T>(
            items: selectorItems!,
            value: selectedValue,
            onChanged: onSelectionChanged,
            title: selectorTitle ?? 'Select $title',
            subtitle: selectorDescription ?? description,
            showWorkspaceStyle: false,
            padding: EdgeInsets.zero,
          )
        else
          Text(
            title,
            style: compact
                ? theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
          ),

        if (!_hasSelector &&
            description != null && description!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            description!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],

        if (status != null || metadata.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (status != null) status!,
              ...metadata.map((item) => HeaderMetadataItem(item: item)),
            ],
          ),
        ],
      ],
    );
  }

  bool get _hasActions =>
      trailing != null || actions.isNotEmpty;

  bool get _hasSelector =>
      selectorItems != null && onSelectionChanged != null;

  Widget _buildActions() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (trailing != null) trailing!,
        ...actions,
      ],
    );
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
