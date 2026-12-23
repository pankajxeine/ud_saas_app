import 'package:material_ui/material_ui.dart';

double contentWorkspaceTabHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final height = size.height;

  if (size.width < 600) {
    return (height * .58).clamp(280.0, 560.0).toDouble();
  }
  if (size.width < 1024) {
    return (height * .66).clamp(360.0, 680.0).toDouble();
  }
  return (height * .72).clamp(480.0, 760.0).toDouble();
}

class ContentWorkspace extends StatelessWidget {
  const ContentWorkspace({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.headerAction,
    this.headerTrailing,
    this.padding = const EdgeInsets.all(24),
    this.headerSpacing = 22,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 14,
    this.expandContent = false,
    this.showHeader = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  final Widget? headerAction;
  final Widget? headerTrailing;

  final Widget child;

  final EdgeInsetsGeometry padding;
  final double headerSpacing;

  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;

  final bool expandContent;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final canExpand = expandContent && constraints.hasBoundedHeight;

        return Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.surface,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? theme.dividerColor.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            mainAxisSize: canExpand ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showHeader) ...[
                _buildHeader(context),
                SizedBox(height: headerSpacing),
              ],
              if (canExpand)
                Expanded(
                  child: child,
                )
              else
                child,
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;
        final heading = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 26, color: theme.colorScheme.primary),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: narrow ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      maxLines: narrow ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!narrow && headerTrailing != null) ...[
              const SizedBox(width: 12),
              headerTrailing!,
            ],
            if (!narrow && headerAction != null) ...[
              const SizedBox(width: 12),
              headerAction!,
            ],
          ],
        );

        if (!narrow || (headerTrailing == null && headerAction == null)) {
          return heading;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading,
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (headerTrailing != null) headerTrailing!,
                if (headerAction != null) headerAction!,
              ],
            ),
          ],
        );
      },
    );
  }
}
