import 'package:material_ui/material_ui.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.breadcrumbs = const [],
    this.actions = const [],
    this.tabs = const [],
    this.selectedTabIndex = 0,
    this.onTabChanged,
    this.leading,
    this.showBreadcrumb = true,
    this.showDivider = true,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 0),
  });

  final String title;
  final String? subtitle;
  final List<String> breadcrumbs;
  final List<Widget> actions;

  final List<String> tabs;
  final int selectedTabIndex;
  final ValueChanged<int>? onTabChanged;

  final Widget? leading;
  final bool showBreadcrumb;
  final bool showDivider;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          if (showBreadcrumb && breadcrumbs.isNotEmpty)
            _buildBreadcrumb(context),

          if (showBreadcrumb && breadcrumbs.isNotEmpty)
            const SizedBox(height: 18),

          // Title and actions
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 5),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  if (isMobile)
                    _buildMobileActions(context)
                  else
                    _buildDesktopActions(),
                ],
              );
            },
          ),

          // Tabs
          if (tabs.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildTabs(context),
          ],

          if (showDivider) const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        for (int i = 0; i < breadcrumbs.length; i++) ...[
          if (i > 0)
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          Text(
            breadcrumbs[i],
            style: theme.textTheme.bodySmall?.copyWith(
              color: i == breadcrumbs.length - 1
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: i == breadcrumbs.length - 1
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDesktopActions() {
    if (actions.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      children: actions,
    );
  }

  Widget _buildMobileActions(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    if (actions.length == 1) {
      return actions.first;
    }

    return PopupMenuButton<int>(
      tooltip: 'More actions',
      icon: const Icon(Icons.more_vert),
      onSelected: (index) {
        // Popup items are intentionally represented by their indexes.
        // Use actionItems if you need executable menu callbacks.
      },
      itemBuilder: (context) => [
        for (int i = 0; i < actions.length; i++)
          PopupMenuItem<int>(value: i, child: Text('Action ${i + 1}')),
      ],
    );
  }

  Widget _buildTabs(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++)
            InkWell(
              onTap: () => onTabChanged?.call(i),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selectedTabIndex == i
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[i],
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selectedTabIndex == i
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: selectedTabIndex == i
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
