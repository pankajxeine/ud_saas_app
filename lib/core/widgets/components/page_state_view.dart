import 'package:material_ui/material_ui.dart';

enum PageStateType {
  empty,
  error,
  loading,
  success,
  info,
  warning,
  noResults,
  unauthorized,
}

class PageStateView extends StatelessWidget {
  final PageStateType type;
  final IconData? icon;
  final String? title;
  final String? message;

  /// Custom action widgets: Retry, Create, Add, Back, etc.
  final Widget? action;

  /// Optional secondary action.
  final Widget? secondaryAction;

  /// Optional content displayed below the message.
  final Widget? content;

  final double iconSize;
  final bool showIcon;

  const PageStateView({
    super.key,
    this.type = PageStateType.empty,
    this.icon,
    this.title,
    this.message,
    this.action,
    this.secondaryAction,
    this.content,
    this.iconSize = 48,
    this.showIcon = true,
  });

  IconData get _defaultIcon {
    switch (type) {
      case PageStateType.empty:
        return Icons.inbox_outlined;
      case PageStateType.error:
        return Icons.error_outline;
      case PageStateType.loading:
        return Icons.hourglass_empty;
      case PageStateType.success:
        return Icons.check_circle_outline;
      case PageStateType.info:
        return Icons.info_outline;
      case PageStateType.warning:
        return Icons.warning_amber_outlined;
      case PageStateType.noResults:
        return Icons.search_off_outlined;
      case PageStateType.unauthorized:
        return Icons.lock_outline;
    }
  }

  String get _defaultTitle {
    switch (type) {
      case PageStateType.empty:
        return 'No data available';
      case PageStateType.error:
        return 'Something went wrong';
      case PageStateType.loading:
        return 'Please wait';
      case PageStateType.success:
        return 'Success';
      case PageStateType.info:
        return 'Information';
      case PageStateType.warning:
        return 'Warning';
      case PageStateType.noResults:
        return 'No results found';
      case PageStateType.unauthorized:
        return 'Access denied';
    }
  }

  Color _iconColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    switch (type) {
      case PageStateType.error:
        return colors.error;
      case PageStateType.success:
        return Colors.green;
      case PageStateType.warning:
        return Colors.orange;
      case PageStateType.loading:
      case PageStateType.empty:
      case PageStateType.info:
      case PageStateType.noResults:
      case PageStateType.unauthorized:
        return colors.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              if (type == PageStateType.loading)
                SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: const CircularProgressIndicator(),
                )
              else
                Icon(
                  icon ?? _defaultIcon,
                  size: iconSize,
                  color: _iconColor(context),
                ),
              const SizedBox(height: 16),
            ],

            Text(
              title ?? _defaultTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),

            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],

            if (content != null) ...[const SizedBox(height: 16), content!],

            if (action != null || secondaryAction != null) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (action != null) action!,
                  if (secondaryAction != null) secondaryAction!,
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
