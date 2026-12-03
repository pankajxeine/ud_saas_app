import 'package:flutter/material.dart';

class SearchEmptyState extends StatelessWidget {
  final String query;
  final VoidCallback onClear;
  final String entityName;
  final VoidCallback? onCreate;
  final String createButtonLabel;

  const SearchEmptyState({
    super.key,
    required this.query,
    required this.onClear,
    this.entityName = 'applications',
    this.onCreate,
    this.createButtonLabel = 'Add',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.search_off,
          size: 40,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 12),
        Text(
          'No $entityName found for "$query".',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            TextButton(onPressed: onClear, child: const Text('Clear search')),
            if (onCreate != null)
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: Text(createButtonLabel),
              ),
          ],
        ),
      ],
    );
  }
}
