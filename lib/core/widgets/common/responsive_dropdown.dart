import 'package:material_ui/material_ui.dart';

import '../../layouts/responsive.dart';
import '../../theme/app_theme.dart';

/// Responsive workspace selector.
///
/// Mobile / Tablet: Bottom sheet
/// Desktop: MenuAnchor
///
/// The selected workspace is presented as a heading,
/// not as a conventional dropdown button.
class ResponsiveDropdown<T> extends StatelessWidget {
  const ResponsiveDropdown({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.hintText,
    this.labelText,
    this.title,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
    this.foregroundColor,
    this.menuMaxHeight = 400,
    this.leadingIcon = Icons.business_outlined,
    this.subtitle,
    this.showWorkspaceStyle = true,
    this.width = 320,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;

  final String? hintText;
  final String? labelText;
  final String? title;
  final String? subtitle;

  final EdgeInsetsGeometry padding;
  final Color? foregroundColor;
  final double menuMaxHeight;

  final IconData leadingIcon;
  final bool showWorkspaceStyle;
  final double width;

  DropdownMenuItem<T>? get _selectedItem {
    for (final item in items) {
      if (item.value == value) return item;
    }
    return null;
  }

  Future<void> _showMobileSheet(BuildContext context) async {
    final selected = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = AppTheme.shellColorScheme(theme.brightness);

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    child: Text(
                      title!,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ...items.map((item) {
                  return _buildMenuItem(
                    context: sheetContext,
                    item: item,
                    selected: item.value == value,
                    colors: colors,
                    onTap: () {
                      Navigator.of(sheetContext).pop(item.value);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      onChanged?.call(selected);
    }
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required DropdownMenuItem<T> item,
    required bool selected,
    required ColorScheme colors,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? colors.surfaceContainerLow : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: item.child,
                  ),
                ),
                if (selected)
                  Icon(Icons.check, size: 18, color: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon(ColorScheme colors) {
    return Container(
      height: 44,
      width: 44,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        leadingIcon,
        color: foregroundColor ?? colors.onSurfaceVariant,
        size: 23,
      ),
    );
  }

  Widget _buildWorkspaceContent(BuildContext context, ColorScheme colors) {
    final selected = _selectedItem;
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showWorkspaceStyle) ...[
          _buildLeadingIcon(colors),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (labelText != null) ...[
                Text(
                  labelText!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
              ],
              DefaultTextStyle(
                style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor ?? colors.onSurface,
                  height: 1.25,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: selected?.child ?? Text(hintText ?? 'Select workspace'),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    height: 1.35,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 32,
          width: 32,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 21,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildTrigger(BuildContext context, VoidCallback onPressed) {
    final theme = Theme.of(context);
    final colors = AppTheme.shellColorScheme(theme.brightness);

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          hoverColor: colors.surfaceContainerLow.withValues(alpha: 0.55),
          child: Padding(
            padding: padding,
            child: _buildWorkspaceContent(context, colors),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ResponsiveLayout.isDesktop(context)) {
      return _buildTrigger(context, () => _showMobileSheet(context));
    }

    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        maximumSize: WidgetStatePropertyAll(Size(280, menuMaxHeight)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surface,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      menuChildren: items.map((item) {
        final theme = Theme.of(context);
        final colors = AppTheme.shellColorScheme(theme.brightness);

        return MenuItemButton(
          onPressed: () => onChanged?.call(item.value),
          style: const ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          child: _buildMenuItem(
            context: context,
            item: item,
            selected: item.value == value,
            colors: colors,
            onTap: () => onChanged?.call(item.value),
          ),
        );
      }).toList(),
      builder: (context, controller, child) {
        return _buildTrigger(context, () {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        });
      },
    );
  }
}
