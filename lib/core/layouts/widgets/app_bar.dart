import 'package:material_ui/material_ui.dart';

import '../layout/layout_scope.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.isMobile,
    this.collapsed = false,
    this.onToggle,
    this.backgroundDecoration,
    this.onBack,

    // Page information
    this.title = 'UD SaaS',
    this.subtitle,
    this.breadcrumbs = const [],
    this.leading,
    this.titleWidget,

    // Actions
    this.showSearch = true,
    this.showNotifications = true,
    this.notificationCount = 0,
    this.showSettings = true,
    this.showProfile = true,

    // Callbacks
    this.onSearch,
    this.onNotifications,
    this.onSettings,
    this.onProfile,
    this.onLogout,

    // Customization
    this.actions = const [],
    this.profileInitials = 'U',
    this.profileName = 'User',
    this.height = 68,
  });

  final bool isMobile;
  final bool collapsed;
  final VoidCallback? onToggle;
  final Decoration? backgroundDecoration;
  final VoidCallback? onBack;

  final String title;
  final String? subtitle;
  final List<String> breadcrumbs;
  final Widget? leading;
  final Widget? titleWidget;

  final bool showSearch;
  final bool showNotifications;
  final int notificationCount;
  final bool showSettings;
  final bool showProfile;

  final VoidCallback? onSearch;
  final VoidCallback? onNotifications;
  final VoidCallback? onSettings;
  final VoidCallback? onProfile;
  final VoidCallback? onLogout;

  final List<Widget> actions;

  final String profileInitials;
  final String profileName;

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = isMobile || constraints.maxWidth < 700;

        return Material(
          color: Colors.transparent,
          child: Container(
            decoration:
                backgroundDecoration ?? BoxDecoration(color: colors.surface),
            height: height,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 8),
            child: Row(
              children: [
                _buildLeading(context),

                SizedBox(width: compact ? 4 : 12),

                Expanded(
                  child:
                      titleWidget ??
                      (breadcrumbs.isEmpty
                          ? _buildTitle(context)
                          : _buildBreadcrumbs(context)),
                ),

                if (showSearch && !compact) ...[
                  _buildSearchButton(context),
                  const SizedBox(width: 8),
                ],

                ...actions,

                if (showNotifications) ...[
                  _buildNotificationButton(context),
                  const SizedBox(width: 4),
                ],

                if (showSettings && !compact) ...[
                  _buildActionButton(
                    context,
                    icon: Icons.settings_outlined,
                    tooltip: 'Settings',
                    onPressed: onSettings,
                  ),
                  const SizedBox(width: 8),
                ],

                if (showProfile) _buildProfile(context, compact: compact),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeading(BuildContext context) {
    if (leading != null) return leading!;

    final children = <Widget>[];

    if (isMobile) {
      children.add(
        IconButton(
          tooltip: 'Open navigation',
          onPressed: MainLayoutScope.of(context).openDrawer,
          icon: const Icon(Icons.menu_rounded),
        ),
      );
    } else if (collapsed && onToggle != null) {
      children.add(
        IconButton(
          tooltip: 'Expand navigation',
          onPressed: onToggle,
          icon: const Icon(Icons.menu_open_rounded),
        ),
      );
    }

    if (onBack != null) {
      children.add(
        IconButton(
          tooltip: 'Back',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      );
    }

    if (children.isEmpty) return const SizedBox(width: 8);

    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  Widget _buildTitle(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _buildBreadcrumbs(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < breadcrumbs.length; index++) ...[
            if (index > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            Text(
              breadcrumbs[index],
              maxLines: 1,
              style: index == breadcrumbs.length - 1
                  ? theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    )
                  : theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: colors.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 21),
    );
  }

  Widget _buildSearchButton(BuildContext context) {
    return _buildActionButton(
      context,
      icon: Icons.search_rounded,
      tooltip: 'Search',
      onPressed: onSearch,
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: 'Notifications',
      onPressed: onNotifications,
      style: IconButton.styleFrom(
        foregroundColor: colors.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Badge(
        isLabelVisible: notificationCount > 0,
        label: Text(
          notificationCount > 99 ? '99+' : notificationCount.toString(),
        ),
        child: const Icon(Icons.notifications_none_rounded, size: 21),
      ),
    );
  }

  Widget _buildProfile(BuildContext context, {required bool compact}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PopupMenuButton<String>(
      tooltip: 'Account menu',
      offset: const Offset(0, 48),
      onSelected: (value) {
        switch (value) {
          case 'profile':
            onProfile?.call();
            break;
          case 'settings':
            onSettings?.call();
            break;
          case 'logout':
            onLogout?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 19),
              SizedBox(width: 12),
              Text('My profile'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 19),
              SizedBox(width: 12),
              Text('Settings'),
            ],
          ),
        ),
        if (onLogout != null) const PopupMenuDivider(),
        if (onLogout != null)
          const PopupMenuItem(
            value: 'logout',
            child: Row(
              children: [
                Icon(Icons.logout_rounded, size: 19),
                SizedBox(width: 12),
                Text('Logout'),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: colors.primaryContainer,
              child: Text(
                profileInitials,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  profileName,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: colors.onSurfaceVariant,
                size: 19,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
