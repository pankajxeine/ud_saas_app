import 'package:material_ui/material_ui.dart';

class AppTabItem {
  final String label;
  final Widget content;
  final IconData? icon;
  final Widget? badge;
  final String? tooltip;

  const AppTabItem({
    required this.label,
    required this.content,
    this.icon,
    this.badge,
    this.tooltip,
  });
}

class AppTabs extends StatefulWidget {
  final List<AppTabItem> tabs;
  final int initialIndex;
  final bool isScrollable;
  final double tabHeight;
  final double iconSize;
  final double spacing;
  final double? contentHeight;
  final EdgeInsetsGeometry contentPadding;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? indicatorColor;
  final Color? dividerColor;
  final TabAlignment? tabAlignment;
  final TabBarIndicatorSize indicatorSize;
  final bool showDivider;
  final ValueChanged<int>? onChanged;

  const AppTabs({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.isScrollable = true,
    this.tabHeight = 56,
    this.iconSize = 20,
    this.spacing = 9,
    this.contentHeight,
    this.contentPadding = EdgeInsets.zero,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.dividerColor,
    this.tabAlignment,
    this.indicatorSize = TabBarIndicatorSize.label,
    this.showDivider = false,
    this.onChanged,
  }) : assert(tabs.length > 0),
       assert(initialIndex >= 0),
       assert(initialIndex < tabs.length);

  @override
  State<AppTabs> createState() => _AppTabsState();
}

class _AppTabsState extends State<AppTabs> with TickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  void _createController() {
    _controller = TabController(
      length: widget.tabs.length,
      initialIndex: widget.initialIndex,
      vsync: this,
    );
    _controller.addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (!_controller.indexIsChanging) {
      widget.onChanged?.call(_controller.index);
    }
  }

  @override
  void didUpdateWidget(covariant AppTabs oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tabs.length != widget.tabs.length) {
      _controller.removeListener(_handleTabChanged);
      _controller.dispose();
      _createController();
    } else if (oldWidget.initialIndex != widget.initialIndex &&
        widget.initialIndex != _controller.index) {
      _controller.animateTo(widget.initialIndex);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTabChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final activeColor = widget.selectedColor ?? colors.primary;
    final inactiveColor = widget.unselectedColor ?? colors.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _controller,
          isScrollable: widget.isScrollable,
          tabAlignment:
              widget.tabAlignment ??
              (widget.isScrollable ? TabAlignment.start : TabAlignment.fill),
          dividerColor: widget.showDivider
              ? widget.dividerColor ?? theme.dividerColor
              : Colors.transparent,
          indicatorColor: widget.indicatorColor ?? activeColor,
          indicatorWeight: 3,
          indicatorSize: widget.indicatorSize,
          labelColor: activeColor,
          unselectedLabelColor: inactiveColor,
          labelStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          tabs: widget.tabs.map((tab) {
            return Tab(
              height: widget.tabHeight,
              child: Tooltip(
                message: tab.tooltip ?? tab.label,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tab.icon != null) ...[
                      Icon(tab.icon, size: widget.iconSize),
                      SizedBox(width: widget.spacing),
                    ],
                    Text(tab.label),
                    if (tab.badge != null) ...[
                      SizedBox(width: widget.spacing),
                      tab.badge!,
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        if (widget.contentHeight != null)
          SizedBox(height: widget.contentHeight, child: _buildTabView())
        else
          Expanded(child: _buildTabView()),
      ],
    );
  }

  Widget _buildTabView() {
    return Padding(
      padding: widget.contentPadding,
      child: TabBarView(
        controller: _controller,
        children: widget.tabs.map((tab) => tab.content).toList(),
      ),
    );
  }
}
