import 'package:material_ui/material_ui.dart';

import 'entity_selection_list.dart';
import 'entity_model.dart';

class EntitySelectionSheet<T> extends StatelessWidget {
  const EntitySelectionSheet({
    super.key,
    required this.items,
    required this.keyBuilder,
    required this.titleBuilder,
    required this.onSelected,
    required this.onClose,
    this.selectedKey,
    this.subtitleBuilder,
    this.descriptionBuilder,
    this.iconBuilder,
    this.iconColorBuilder,
    this.statusBuilder,
    this.metadataBuilder,
    this.initialSearchQuery = '',
    this.title = 'Select item',
    this.searchHint = 'Search...',
  });

  final List<T> items;
  final Object Function(T item) keyBuilder;
  final String Function(T item) titleBuilder;
  final String Function(T item)? subtitleBuilder;
  final String Function(T item)? descriptionBuilder;

  final ValueChanged<T> onSelected;
  final VoidCallback onClose;

  final Object? selectedKey;
  final IconData Function(T item)? iconBuilder;
  final Color Function(T item)? iconColorBuilder;
  final EntityStatus Function(T item)? statusBuilder;
  final List<EntityMetadata> Function(T item)? metadataBuilder;

  final String initialSearchQuery;
  final String title;
  final String searchHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 34,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: EntitySelectionList<T>(
                items: items,
                keyBuilder: keyBuilder,
                titleBuilder: titleBuilder,
                subtitleBuilder: subtitleBuilder,
                descriptionBuilder: descriptionBuilder,
                selectedKey: selectedKey,
                iconBuilder: iconBuilder,
                iconColorBuilder: iconColorBuilder,
                statusBuilder: statusBuilder,
                metadataBuilder: metadataBuilder,
                onSelected: onSelected,
                initialSearchQuery: initialSearchQuery,
                searchHint: searchHint,
                showHeader: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
