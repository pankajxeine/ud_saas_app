import 'package:material_ui/material_ui.dart';

import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import '../../../utils/utils.dart';

class ModuleDependenciesWidget extends StatelessWidget {
  final List<JsonMap> dependencies;
  final VoidCallback? onCreate;
  final ValueChanged<JsonMap>? onEdit;

  const ModuleDependenciesWidget({
    super.key,
    required this.dependencies,
    this.onCreate,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return ContentWorkspace(
      title: 'Dependencies',
      subtitle: '${dependencies.length} dependencies configured',
      icon: Icons.link_outlined,
      expandContent: true,
      headerAction: FilledButton.icon(
        onPressed: onCreate,
        icon: const Icon(Icons.add, size: 17),
        label: const Text('Add Dependency'),
      ),
      child: dependencies.isEmpty
          ? const _EmptyContent(
              icon: Icons.link_outlined,
              title: 'No dependencies configured',
              message:
                  'Add dependencies to define which other modules this module requires.',
            )
          : ListView.separated(
              itemCount: dependencies.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final dependency = dependencies[index];

                final name =
                    dependency['name']?.toString() ??
                    dependency['module_code']?.toString() ??
                    dependency['requires_module_code']?.toString() ??
                    'Module Dependency';

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.link_outlined),
                    ),
                    title: Text(name),
                    subtitle: Text(
                      dependency['description']?.toString() ??
                          'Dependency configuration',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatusChip(
                          label: _displayBool(dependency['is_active']),
                        ),
                        if (onEdit != null)
                          IconButton(
                            tooltip: 'Edit dependency',
                            onPressed: () => onEdit!(dependency),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyContent({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return PageStateView(
      type: PageStateType.empty,
      icon: icon,
      title: title,
      message: message,
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;

  const _StatusChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}

String _displayBool(dynamic value) {
  if (value == null) return '-';
  if (value is bool) return value ? 'Yes' : 'No';
  return value.toString();
}
