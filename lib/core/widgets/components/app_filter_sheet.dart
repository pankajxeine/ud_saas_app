import 'package:material_ui/material_ui.dart';

import 'app_shell_panel_scope.dart';

enum AppFilterPresentation { overlay, split, auto }

enum AppFilterSheetMode { auto, right, bottom }

class AppFilterSheet extends StatefulWidget {
  final Widget mainContent;
  final Widget child;

  final bool open;
  final VoidCallback onClose;

  final String title;

  /// Stable identity for the content rendered in the shell split panel.
  /// Do not use the child widget instance here: callers commonly rebuild the
  /// child on every frame, which would continuously re-register the panel.
  final Object? contentIdentity;

  final AppFilterPresentation presentation;
  final AppFilterSheetMode mode;

  final double width;
  final double mobileHeightFactor;
  final double desktopBreakpoint;
  final double mobileBreakpoint;

  final Duration animationDuration;

  final bool showBackdrop;
  final bool showHeader;

  final EdgeInsetsGeometry padding;

  const AppFilterSheet({
    super.key,
    required this.mainContent,
    required this.child,
    required this.open,
    required this.onClose,
    this.title = 'Filters',
    this.contentIdentity,
    this.presentation = AppFilterPresentation.overlay,
    this.mode = AppFilterSheetMode.auto,
    this.width = 340,
    this.mobileHeightFactor = 0.85,
    this.desktopBreakpoint = 1024,
    this.mobileBreakpoint = 600,
    this.animationDuration = const Duration(milliseconds: 300),
    this.showBackdrop = true,
    this.showHeader = true,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  State<AppFilterSheet> createState() => _AppFilterSheetState();
}

class _AppFilterSheetState extends State<AppFilterSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _rightSlideAnimation;
  late final Animation<Offset> _bottomSlideAnimation;
  AppShellPanelController? _shellPanelController;
  bool _shellPanelUpdateScheduled = false;
  bool _shouldUseShellPanel = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      reverseDuration: widget.animationDuration,
      value: widget.open ? 1 : 0,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _rightSlideAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _bottomSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(covariant AppFilterSheet oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
      _controller.reverseDuration = widget.animationDuration;
    }

    if (oldWidget.open != widget.open) {
      if (widget.open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _shellPanelController?.hidePanel(this);
    _controller.dispose();
    super.dispose();
  }

  void _syncShellPanel({
    required AppShellPanelController? controller,
    required bool useShellSplit,
  }) {
    final previousController = _shellPanelController;
    _shellPanelController = controller;
    _shouldUseShellPanel = controller != null && useShellSplit;

    if (controller == null && previousController == null) return;
    if (_shellPanelUpdateScheduled) return;

    final nextConfiguration = _shouldUseShellPanel
        ? _shellPanelConfiguration()
        : null;
    final needsUpdate = nextConfiguration != null
        ? !controller!.hasConfiguration(this, nextConfiguration)
        : controller?.hasPanel(this) == true ||
              (previousController != null &&
                  !identical(previousController, controller) &&
                  previousController.hasPanel(this));
    if (!needsUpdate) return;

    _shellPanelUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shellPanelUpdateScheduled = false;
      if (!mounted) return;

      final currentController = _shellPanelController;
      if (previousController != null &&
          !identical(previousController, currentController)) {
        previousController.hidePanel(this);
      }

      if (currentController == null || !_shouldUseShellPanel) {
        currentController?.hidePanel(this);
        return;
      }

      currentController.showPanel(this, _shellPanelConfiguration());
    });
  }

  AppShellPanelConfiguration _shellPanelConfiguration() {
    return AppShellPanelConfiguration(
      width: widget.width,
      animation: _controller,
      panelBuilder: (_) => Padding(
        padding: const EdgeInsets.only(left: 12),
        child: _buildPanel(useCard: true),
      ),
      contentIdentity: widget.contentIdentity ?? widget.title,
      title: widget.title,
      showHeader: widget.showHeader,
      padding: widget.padding,
    );
  }

  bool _useSplit(double screenWidth) {
    switch (widget.presentation) {
      case AppFilterPresentation.overlay:
        return false;
      case AppFilterPresentation.split:
      case AppFilterPresentation.auto:
        return screenWidth >= widget.desktopBreakpoint;
    }
  }

  AppFilterSheetMode _resolveMode(double screenWidth) {
    if (widget.mode != AppFilterSheetMode.auto) {
      return widget.mode;
    }

    return screenWidth < widget.mobileBreakpoint
        ? AppFilterSheetMode.bottom
        : AppFilterSheetMode.right;
  }

  Color get _dividerColor =>
      Theme.of(context).colorScheme.outlineVariant.withOpacity(0.65);

  Widget _buildHeader() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.tune_rounded, size: 19, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Refine your results',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: widget.onClose,
              borderRadius: BorderRadius.circular(10),
              child: const SizedBox(
                width: 36,
                height: 36,
                child: Icon(Icons.close_rounded, size: 19),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel({bool useCard = false}) {
    final theme = Theme.of(context);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader) ...[
          _buildHeader(),
          Divider(height: 1, thickness: 1, color: _dividerColor),
        ],
        Expanded(
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ],
    );

    if (useCard) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    return Container(color: Colors.transparent, child: content);
  }

  Widget _buildSplitLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: widget.mainContent),
        ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Align(
                alignment: Alignment.centerRight,
                widthFactor: _controller.value,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(width: widget.width, child: child),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: _buildPanel(useCard: true),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackdrop() {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !widget.showBackdrop || !widget.open,
        child: GestureDetector(
          onTap: widget.onClose,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return ColoredBox(
                color: Colors.black.withOpacity(0.22 * _controller.value),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRightOverlay() {
    return Stack(
      children: [
        widget.mainContent,
        _buildBackdrop(),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: IgnorePointer(
              ignoring: !widget.open,
              child: SlideTransition(
                position: _rightSlideAnimation,
                child: SizedBox(
                  width: widget.width,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    elevation: 8,
                    child: _buildPanel(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomOverlay() {
    return Stack(
      children: [
        widget.mainContent,
        _buildBackdrop(),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height:
              MediaQuery.of(context).size.height * widget.mobileHeightFactor,
          child: IgnorePointer(
            ignoring: !widget.open,
            child: SlideTransition(
              position: _bottomSlideAnimation,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                elevation: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildPanel(
                  // border: Border(
                  //   left: BorderSide(color: _dividerColor),
                  //   top: BorderSide(color: _dividerColor),
                  // ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shellPanelController = AppShellPanelScope.maybeOf(context);
        final shellPanelWidth = shellPanelController?.hasPanel(this) == true
            ? widget.width + 12
            : 0;
        final screenWidth = constraints.maxWidth + shellPanelWidth;
        final useSplit = _useSplit(screenWidth);

        _syncShellPanel(
          controller: shellPanelController,
          useShellSplit: useSplit && shellPanelController != null,
        );

        if (useSplit) {
          if (shellPanelController != null) {
            return widget.mainContent;
          }
          return _buildSplitLayout();
        }

        final resolvedMode = _resolveMode(screenWidth);

        if (resolvedMode == AppFilterSheetMode.bottom) {
          return _buildBottomOverlay();
        }

        return _buildRightOverlay();
      },
    );
  }
}
