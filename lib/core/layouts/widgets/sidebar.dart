import 'package:material_ui/material_ui.dart';

class AppSidebarItem {
  const AppSidebarItem({
    required this.title,
    required this.icon,
    this.route,
    this.children = const [],
    this.badge,
  });

  final String title;
  final IconData icon;
  final String? route;
  final List<AppSidebarItem> children;
  final String? badge;
}

class AppSidebarGroup {
  const AppSidebarGroup({required this.title, required this.items});

  final String title;
  final List<AppSidebarItem> items;
}

class AppSidebar extends StatefulWidget {
  const AppSidebar({
    super.key,
    required this.groups,
    required this.selectedRoute,
    required this.onNavigate,
    this.collapsed = false,
    this.onCollapsedChanged,
    this.footer,
    this.logo,
    this.appName = 'UD Workspace',
    this.workspaceName = 'My Workspace',
  });

  final List<AppSidebarGroup> groups;
  final String selectedRoute;
  final ValueChanged<String> onNavigate;

  final bool collapsed;
  final ValueChanged<bool>? onCollapsedChanged;

  final Widget? footer;
  final Widget? logo;

  final String appName;
  final String workspaceName;

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  final Set<String> _expandedItems = {};

  static const _primary = Color(0xFF315DAB);
  static const _background = Color(0xFFFFFFFF);
  static const _text = Color(0xFF34435B);
  static const _muted = Color(0xFF8490A2);
  static const _selectedBackground = Color(0xFFEAF0FC);

  @override
  void initState() {
    super.initState();
    _expandSelectedParents();
  }

  @override
  void didUpdateWidget(covariant AppSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedRoute != widget.selectedRoute) {
      _expandSelectedParents();
    }
  }

  void _expandSelectedParents() {
    for (final group in widget.groups) {
      for (final item in group.items) {
        if (_containsRoute(item, widget.selectedRoute)) {
          _expandedItems.add(item.title);
        }
      }
    }
  }

  bool _containsRoute(AppSidebarItem item, String route) {
    if (item.route == route) return true;

    return item.children.any((child) => _containsRoute(child, route));
  }

  void _toggleExpanded(String title) {
    setState(() {
      if (_expandedItems.contains(title)) {
        _expandedItems.remove(title);
      } else {
        _expandedItems.add(title);
      }
    });
  }

  void _navigate(String? route) {
    if (route == null || route.isEmpty) return;
    widget.onNavigate(route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: widget.collapsed ? 76 : 258,
      decoration: BoxDecoration(
        color: _background,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          if (!widget.collapsed) _buildWorkspace(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              children: [
                for (final group in widget.groups) ...[
                  if (!widget.collapsed) _buildSectionTitle(group.title),
                  for (final item in group.items) _buildItem(item),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          if (widget.footer != null)
            _buildCustomFooter()
          else
            _buildDefaultFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 70,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            widget.logo ??
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.layers_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
            if (!widget.collapsed) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF17243A),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
            IconButton(
              onPressed: () {
                widget.onCollapsedChanged?.call(!widget.collapsed);
              },
              tooltip: widget.collapsed ? 'Expand sidebar' : 'Collapse sidebar',
              icon: Icon(
                widget.collapsed ? Icons.menu_rounded : Icons.menu_open_rounded,
                size: 21,
                color: _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspace() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1EAFE),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.business_outlined,
                    color: _primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.workspaceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _text,
                        ),
                      ),
                      const Text(
                        'Enterprise plan',
                        style: TextStyle(fontSize: 10, color: _muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.unfold_more_rounded, size: 18, color: _muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: _muted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildItem(AppSidebarItem item, {int depth = 0}) {
    final hasChildren = item.children.isNotEmpty;
    final selected = _containsRoute(item, widget.selectedRoute);
    final expanded = _expandedItems.contains(item.title);
    final collapsed = widget.collapsed;

    if (collapsed && depth == 0 && hasChildren) {
      return Tooltip(
        message: item.title,
        child: _buildTile(
          item: item,
          selected: selected,
          onTap: () {
            widget.onCollapsedChanged?.call(false);
            setState(() => _expandedItems.add(item.title));
          },
        ),
      );
    }

    return Column(
      children: [
        Tooltip(
          message: collapsed ? item.title : '',
          child: _buildTile(
            item: item,
            selected: selected,
            depth: depth,
            expanded: expanded,
            hasChildren: hasChildren,
            onTap: () {
              if (hasChildren) {
                _toggleExpanded(item.title);
              } else {
                _navigate(item.route);
              }
            },
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: hasChildren && expanded && !collapsed
              ? Column(
                  children: item.children.map((child) {
                    return _buildItem(child, depth: depth + 1);
                  }).toList(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildTile({
    required AppSidebarItem item,
    required bool selected,
    required VoidCallback onTap,
    int depth = 0,
    bool expanded = false,
    bool hasChildren = false,
  }) {
    final collapsed = widget.collapsed;

    return Padding(
      padding: EdgeInsets.only(left: depth == 0 ? 0 : 14, bottom: 3),
      child: Material(
        color: selected && !hasChildren
            ? _selectedBackground
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: const Color(0xFFF3F6FB),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: selected ? _primary : const Color(0xFF65738A),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? _primary : _text,
                      ),
                    ),
                  ),
                  if (item.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0FC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.badge!,
                        style: const TextStyle(
                          color: _primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (hasChildren)
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: _muted,
                      size: 19,
                    ),
                  if (selected && !hasChildren)
                    Container(
                      width: 3,
                      height: 22,
                      decoration: BoxDecoration(
                        color: _primary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultFooter() {
    return Column(
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: widget.collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFEAF0FC),
                child: Text(
                  'UD',
                  style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              if (!widget.collapsed) ...[
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _text,
                        ),
                      ),
                      Text(
                        'Workspace admin',
                        style: TextStyle(fontSize: 10, color: _muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz_rounded, color: _muted),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomFooter() {
    return Column(
      children: [
        const Divider(height: 1),
        Padding(padding: const EdgeInsets.all(12), child: widget.footer!),
      ],
    );
  }
}
