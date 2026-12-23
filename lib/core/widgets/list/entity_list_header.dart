import 'package:material_ui/material_ui.dart';

import 'entity_model.dart';

class EntityListHeader extends StatelessWidget {
  const EntityListHeader({
    super.key,
    required this.title,
    this.description,
    this.createButtonLabel = 'Create',
    this.onCreate,
    this.actions = const [],
  });

  final String title;
  final String? description;
  final String createButtonLabel;
  final VoidCallback? onCreate;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 6),
                Text(
                  description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onCreate != null) ...[
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: Text(createButtonLabel),
          ),
        ],
        for (final action in actions) ...[const SizedBox(width: 8), action],
      ],
    );
  }
}

class EntityListStatistics extends StatelessWidget {
  const EntityListStatistics({super.key, required this.stats});

  final List<EntityStat> stats;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => _EntityStatChip(stat: stats[index]),
      ),
    );
  }
}

class _EntityStatChip extends StatelessWidget {
  const _EntityStatChip({required this.stat});

  final EntityStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statColor = stat.color ?? theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: stat.color?.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statColor.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, size: 15, color: stat.color),
          const SizedBox(width: 6),
          Text(
            stat.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            stat.value,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: stat.color,
            ),
          ),
        ],
      ),
    );
  }
}
