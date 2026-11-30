import 'package:flutter/material.dart';

class SearchEmptyState extends StatelessWidget {
  final String query;
  final VoidCallback onClear;

  const SearchEmptyState({
    super.key,
    required this.query,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.search_off, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'No applications found for "$query".',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        TextButton(onPressed: onClear, child: const Text('Clear search')),
      ],
    );
  }
}
