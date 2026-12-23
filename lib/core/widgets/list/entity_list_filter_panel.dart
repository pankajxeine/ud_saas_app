import 'package:material_ui/material_ui.dart';

import 'entity_model.dart';

class EntityListFilterPanel extends StatelessWidget {
  const EntityListFilterPanel({
    super.key,
    required this.statusFilter,
    required this.onStatusFilterChanged,
    required this.onClear,
    required this.onApply,
    this.showStatusFilter = true,
    this.extraFilters,
  });

  final EntityStatusFilter statusFilter;
  final ValueChanged<EntityStatusFilter> onStatusFilterChanged;
  final VoidCallback onClear;
  final VoidCallback onApply;
  final bool showStatusFilter;
  final Widget? extraFilters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showStatusFilter) ...[
                  Text(
                    'Status',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RadioGroup<EntityStatusFilter>(
                    groupValue: statusFilter,
                    onChanged: (value) {
                      if (value != null) onStatusFilterChanged(value);
                    },
                    child: Column(
                      children: [
                        _statusOption('All', EntityStatusFilter.all),
                        _statusOption('Active', EntityStatusFilter.active),
                        _statusOption('Inactive', EntityStatusFilter.inactive),
                      ],
                    ),
                  ),
                ],
                if (extraFilters != null) ...[
                  if (showStatusFilter) const SizedBox(height: 24),
                  extraFilters!,
                ],
              ],
            ),
          ),
        ),
        const Divider(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onClear,
                child: const Text('Reset'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onApply,
                child: const Text('Apply filters'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusOption(String label, EntityStatusFilter value) {
    return RadioListTile<EntityStatusFilter>(
      value: value,
      title: Text(label),
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}
