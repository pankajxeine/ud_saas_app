import 'package:material_ui/material_ui.dart';

class AppShellPanelConfiguration {
  const AppShellPanelConfiguration({
    required this.width,
    required this.animation,
    required this.panelBuilder,
    required this.contentIdentity,
    required this.title,
    required this.showHeader,
    required this.padding,
  });

  final double width;
  final Animation<double> animation;
  final WidgetBuilder panelBuilder;
  /// Stable identity for panel content. This may be a widget, string, key,
  /// or any other immutable token supplied by the owner.
  final Object contentIdentity;
  final String title;
  final bool showHeader;
  final EdgeInsetsGeometry padding;

  bool matches(AppShellPanelConfiguration other) {
    return width == other.width &&
        identical(animation, other.animation) &&
        identical(contentIdentity, other.contentIdentity) &&
        title == other.title &&
        showHeader == other.showHeader &&
        padding == other.padding;
  }
}

class AppShellPanelController extends ChangeNotifier {
  Object? _owner;
  AppShellPanelConfiguration? _configuration;

  AppShellPanelConfiguration? get configuration => _configuration;

  bool hasPanel(Object owner) {
    return identical(_owner, owner) && _configuration != null;
  }

  bool hasConfiguration(
    Object owner,
    AppShellPanelConfiguration configuration,
  ) {
    return identical(_owner, owner) &&
        _configuration?.matches(configuration) == true;
  }

  void showPanel(Object owner, AppShellPanelConfiguration configuration) {
    if (identical(_owner, owner) &&
        _configuration?.matches(configuration) == true) {
      return;
    }

    _owner = owner;
    _configuration = configuration;
    notifyListeners();
  }

  void hidePanel(Object owner) {
    if (!identical(_owner, owner)) return;

    _owner = null;
    _configuration = null;
    notifyListeners();
  }
}

class AppShellPanelScope extends InheritedWidget {
  const AppShellPanelScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppShellPanelController controller;

  static AppShellPanelController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppShellPanelScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(AppShellPanelScope oldWidget) {
    return controller != oldWidget.controller;
  }
}
