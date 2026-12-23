import 'package:material_ui/material_ui.dart';

import 'entity_model.dart';

enum EntityCardLayout { grid, list }

class EntityCard<T> extends StatelessWidget {
  final T item;

  final String title;
  final Color? titleColor;
  final FontWeight? titleFontWeight;
  final String? subtitle;
  final String? description;

  final IconData icon;
  final Color? iconColor;

  final EntityStatus? status;
  final List<EntityMetadata> metadata;

  final Widget? leading;
  final Widget? trailing;

  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Controls whether the card is displayed vertically or horizontally.
  final EntityCardLayout layout;

  const EntityCard({
    super.key,
    required this.item,
    required this.title,
    this.titleColor,
    this.titleFontWeight,
    this.subtitle,
    this.description,
    required this.icon,
    this.iconColor,
    this.status,
    this.metadata = const [],
    this.leading,
    this.trailing,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.layout = EntityCardLayout.grid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: layout == EntityCardLayout.grid
            ? _buildGridCard(context)
            : _buildListCard(context),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMPACT GRID CARD
  // ---------------------------------------------------------------------------

  Widget _buildGridCard(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Title + Actions
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildLeading(context, size: 36),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTitle(
                  context,
                  titleStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _buildTrailing(context),
            ],
          ),

          // Description
          if (description?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.25,
              ),
            ),
          ],

          // Metadata
          if (metadata.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildMetadata(),
          ],

          // Footer: Status + Arrow
          // if (status != null || onTap != null) ...[
          //   const SizedBox(height: 8),
          //   Row(
          //     children: [
          //       if (status != null) _EntityStatusBadge(status: status!),
          //       const Spacer(),
          //       if (onTap != null)
          //         Icon(
          //           Icons.arrow_forward_rounded,
          //           size: 15,
          //           color: theme.colorScheme.onSurfaceVariant,
          //         ),
          //     ],
          //   ),
          // ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMPACT LIST CARD
  // ---------------------------------------------------------------------------

  Widget _buildListCard(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Leading icon
          _buildLeading(context, size: 34),
          const SizedBox(width: 10),

          // Main content
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(
                  context,
                  titleStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Description
                if (description?.isNotEmpty == true) ...[
                  const SizedBox(height: 2),
                  Text(
                    description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],

                // Metadata
                if (metadata.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _buildMetadata(),
                ],
              ],
            ),
          ),

          // // Status
          // if (status != null) ...[
          //   const SizedBox(width: 8),
          //   _EntityStatusBadge(status: status!),
          // ],

          // Actions
          if (trailing != null || onEdit != null || onDelete != null) ...[
            const SizedBox(width: 2),
            _buildTrailing(context),
          ],

          // Navigation
          if (onTap != null) ...[
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED COMPONENTS
  // ---------------------------------------------------------------------------

  Widget _buildLeading(BuildContext context, {required double size}) {
    final theme = Theme.of(context);
    final color = iconColor ?? theme.colorScheme.primary;

    if (leading != null) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: leading),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }

  Widget _buildTitle(BuildContext context, {TextStyle? titleStyle}) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    titleStyle?.copyWith(
                      color: titleColor ?? titleStyle.color,
                      fontWeight: titleFontWeight ?? titleStyle.fontWeight,
                    ) ??
                    theme.textTheme.titleSmall?.copyWith(
                      color: titleColor,
                      fontWeight: titleFontWeight ?? FontWeight.w600,
                    ),
              ),
            ),

            if (status != null) ...[
              const SizedBox(width: 8),
              _EntityStatusBadge(status: status!),
            ],
          ],
        ),

        if (subtitle?.isNotEmpty == true)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _buildMetadata() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: metadata.map((metadata) {
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MetadataChip(metadata: metadata),
          );
        }).toList(),
      ),
    );
    // return Wrap(
    //   spacing: 5,
    //   runSpacing: 4,
    //   children: metadata.map((item) {
    //     return _MetadataChip(metadata: item);
    //   }).toList(),
    // );
  }

  Widget _buildTrailing(BuildContext context) {
    if (trailing != null) {
      return trailing!;
    }

    return _buildActions(context);
  }

  Widget _buildActions(BuildContext context) {
    if (onEdit == null && onDelete == null) {
      return const SizedBox.shrink();
    }

    return PopupMenuButton<String>(
      tooltip: 'More actions',
      icon: const Icon(Icons.more_vert_rounded, size: 18),
      iconSize: 18,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit?.call();
        }

        if (value == 'delete') {
          onDelete?.call();
        }
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 18),
                SizedBox(width: 8),
                Text('Edit'),
              ],
            ),
          ),

        if (onDelete != null)
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// COMPACT METADATA CHIP
// -----------------------------------------------------------------------------

class _MetadataChip extends StatelessWidget {
  final EntityMetadata metadata;

  const _MetadataChip({required this.metadata});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipColor =
        metadata.color ?? theme.colorScheme.surfaceContainerHighest;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: chipColor.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (metadata.icon != null) ...[
            Icon(metadata.icon, size: 12, color: chipColor),
            const SizedBox(width: 4),
          ],

          Text(
            metadata.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// COMPACT STATUS BADGE
// -----------------------------------------------------------------------------

class _EntityStatusBadge extends StatelessWidget {
  final EntityStatus status;

  const _EntityStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final color = switch (status) {
      EntityStatus.active => Colors.green,
      EntityStatus.inactive => Colors.grey,
      EntityStatus.draft => Colors.orange,
      EntityStatus.pending => Colors.blue,
      EntityStatus.archived => Colors.blueGrey,
    };

    final label = switch (status) {
      EntityStatus.active => 'Active',
      EntityStatus.inactive => 'Inactive',
      EntityStatus.draft => 'Draft',
      EntityStatus.pending => 'Pending',
      EntityStatus.archived => 'Archived',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
