// -----------------------------------------------------------------------------
// Status Tile
// -----------------------------------------------------------------------------
import 'package:material_ui/material_ui.dart';

class StatusTile extends StatelessWidget {
  const StatusTile({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final background = isActive
        ? scheme.tertiaryContainer
        : scheme.surfaceContainerHighest;

    final foreground = isActive
        ? scheme.onTertiaryContainer
        : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.pause_circle_outline,
            size: 13,
            color: foreground,
          ),
          const SizedBox(width: 5),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
