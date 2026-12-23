import 'package:material_ui/material_ui.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';

class CatalogPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const CatalogPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class CatalogStatusBadge extends StatelessWidget {
  final bool active;

  const CatalogStatusBadge({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.green : Colors.grey;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          active ? 'Active' : 'Inactive',
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    );
  }
}

class CatalogEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onAction;
  final String actionLabel;

  const CatalogEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.onAction,
    this.actionLabel = 'Create',
  });

  @override
  Widget build(BuildContext context) {
    return PageStateView(
      type: PageStateType.empty,
      icon: Icons.inventory_2_outlined,
      title: title,
      message: message,
      action: onAction == null
          ? null
          : FilledButton(onPressed: onAction, child: Text(actionLabel)),
    );
  }
}

class CatalogSurfaceSelector extends StatelessWidget {
  final List<String> selectedIds;
  final List<dynamic> surfaces;
  final ValueChanged<List<String>> onChanged;

  const CatalogSurfaceSelector({
    super.key,
    required this.selectedIds,
    required this.surfaces,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: surfaces.map((surface) {
        final id = surface.surfaceId as String;
        return FilterChip(
          label: Text(surface.name as String),
          selected: selectedIds.contains(id),
          onSelected: (selected) {
            final next = [...selectedIds];
            if (selected) {
              next.add(id);
            } else {
              next.remove(id);
            }
            onChanged(next);
          },
        );
      }).toList(),
    );
  }
}
