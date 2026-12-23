import 'package:material_ui/material_ui.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final double? elevation;
  final bool showBorder;
  final bool showHeaderDivider;
  final CrossAxisAlignment crossAxisAlignment;

  const AppCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    this.headerPadding = EdgeInsets.zero,
    this.margin,
    this.borderRadius = 14,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.elevation = 0,
    this.showBorder = true,
    this.showHeaderDivider = false,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  bool get _hasHeader =>
      title != null ||
      subtitle != null ||
      icon != null ||
      leading != null ||
      trailing != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation ?? 0,
      color: backgroundColor ?? colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: showBorder
            ? BorderSide(
                color: borderColor ?? theme.dividerColor.withValues(alpha: 0.3),
              )
            : BorderSide.none,
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasHeader) ...[
              Padding(
                padding: headerPadding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (leading != null)
                      leading!
                    else if (icon != null)
                      Icon(icon, size: 22, color: iconColor ?? colors.primary),
                    if (leading != null || icon != null)
                      const SizedBox(width: 12),
                    if (title != null || subtitle != null)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (title != null)
                              Text(
                                title!,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                subtitle!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
              if (showHeaderDivider) ...[
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 14),
              ] else if (title != null ||
                  subtitle != null ||
                  icon != null ||
                  leading != null ||
                  trailing != null) ...[
                const SizedBox(height: 18),
              ],
            ],
            child,
          ],
        ),
      ),
    );
  }
}
