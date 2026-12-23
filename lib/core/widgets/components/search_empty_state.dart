import 'package:material_ui/material_ui.dart';

import 'page_state_view.dart';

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
    return PageStateView(
      type: PageStateType.noResults,
      title: 'No $entityName found',
      message: 'No $entityName found for "$query".',
      action: TextButton(onPressed: onClear, child: const Text('Clear search')),
      secondaryAction: onCreate == null
          ? null
          : FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(createButtonLabel),
            ),
    );
  }
}
