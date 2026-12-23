import 'package:material_ui/material_ui.dart';

/// Reusable page template with responsive layouts.
///
/// Layout:
/// - Desktop: desktopChild
/// - Tablet: tabletChild ?? desktopChild
/// - Mobile: mobileChild ?? tabletChild ?? desktopChild
///
/// Provides:
/// - Background color
/// - SafeArea
/// - Optional header
/// - Expanded body
/// - Responsive breakpoints
/// - Consistent padding
class PageResponsiveLayout extends StatelessWidget {
  const PageResponsiveLayout({
    super.key,
    required this.desktopChild,
    this.tabletChild,
    this.mobileChild,
    this.header,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(12),
    this.headerPadding,
    this.desktopBreakpoint = 1100,
    this.tabletBreakpoint = 700,
    this.safeArea = true,
    this.scrollable = false,
  });

  /// Desktop layout. Required.
  final Widget desktopChild;

  /// Tablet layout.
  /// Defaults to [desktopChild] if not provided.
  final Widget? tabletChild;

  /// Mobile layout.
  /// Defaults to [tabletChild] if provided,
  /// otherwise [desktopChild].
  final Widget? mobileChild;

  /// Optional page header.
  final Widget? header;

  /// Optional background color.
  /// Defaults to Theme.surfaceContainer.
  final Color? backgroundColor;

  /// Padding around the page content.
  final EdgeInsetsGeometry padding;

  /// Padding around the header.
  /// Defaults to horizontal 12 and vertical 8.
  final EdgeInsetsGeometry? headerPadding;

  /// Minimum width for desktop layout.
  final double desktopBreakpoint;

  /// Minimum width for tablet layout.
  final double tabletBreakpoint;

  /// Whether SafeArea should be applied.
  final bool safeArea;

  /// Whether to wrap the selected body with SingleChildScrollView.
  ///
  /// Use false when the child already contains its own scrollable
  /// widget or needs to occupy the available height.
  final bool scrollable;

  Widget _resolveChild(double width) {
    if (width >= desktopBreakpoint) {
      return desktopChild;
    }

    if (width >= tabletBreakpoint) {
      return tabletChild ?? desktopChild;
    }

    return mobileChild ?? tabletChild ?? desktopChild;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: backgroundColor ?? theme.colorScheme.surfaceContainer,
      child: safeArea
          ? SafeArea(child: _buildPage(context))
          : _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return Column(
      children: [
        if (header != null)
          Padding(
            padding:
                headerPadding ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: header!,
          ),
        Expanded(
          child: Padding(
            padding: padding,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final child = _resolveChild(constraints.maxWidth);

                if (scrollable) {
                  return SingleChildScrollView(child: child);
                }

                return child;
              },
            ),
          ),
        ),
      ],
    );
  }
}
