import 'package:material_ui/material_ui.dart';

import 'catalog_navigation_surface.dart';

class NavigationSurfaceConfigPage extends StatefulWidget {
  final String navigationId;
  final List<CatalogNavigationSurface> surfaces;

  /// Called when the user saves the configuration.
  final Future<void> Function(List<CatalogNavigationSurface> surfaces) onSave;

  const NavigationSurfaceConfigPage({
    super.key,
    required this.navigationId,
    required this.surfaces,
    required this.onSave,
  });

  @override
  State<NavigationSurfaceConfigPage> createState() =>
      _NavigationSurfaceConfigPageState();
}

class _NavigationSurfaceConfigPageState
    extends State<NavigationSurfaceConfigPage> {
  late List<CatalogNavigationSurface> _surfaces;

  bool _isSaving = false;

  static const List<_SurfaceDefinition> _definitions = [
    _SurfaceDefinition(
      code: 'sidebar',
      name: 'Sidebar',
      description: 'Display navigation in the main application sidebar.',
      icon: Icons.view_sidebar_outlined,
      defaultVisible: true,
    ),
    _SurfaceDefinition(
      code: 'rail',
      name: 'Navigation Rail',
      description: 'Display navigation in a compact vertical navigation rail.',
      icon: Icons.view_week_outlined,
      defaultVisible: true,
    ),
    _SurfaceDefinition(
      code: 'bottom_bar',
      name: 'Bottom Bar',
      description: 'Display navigation in the mobile bottom navigation bar.',
      icon: Icons.vertical_align_bottom,
      defaultVisible: false,
    ),
    _SurfaceDefinition(
      code: 'topbar',
      name: 'Top Bar',
      description: 'Display navigation in the application top bar.',
      icon: Icons.view_day_outlined,
      defaultVisible: true,
    ),
    _SurfaceDefinition(
      code: 'mobile_drawer',
      name: 'Mobile Drawer',
      description: 'Display navigation in the mobile navigation drawer.',
      icon: Icons.menu,
      defaultVisible: true,
    ),
    _SurfaceDefinition(
      code: 'quick_access',
      name: 'Quick Access',
      description: 'Make this navigation available in quick access.',
      icon: Icons.bolt_outlined,
      defaultVisible: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeSurfaces();
  }

  @override
  void didUpdateWidget(covariant NavigationSurfaceConfigPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.navigationId != widget.navigationId ||
        oldWidget.surfaces != widget.surfaces) {
      _initializeSurfaces();
    }
  }

  void _initializeSurfaces() {
    final existing = {
      for (final surface in widget.surfaces) surface.surfaceCode: surface,
    };

    _surfaces = _definitions.asMap().entries.map((entry) {
      final index = entry.key;
      final definition = entry.value;

      return existing[definition.code] ??
          CatalogNavigationSurface(
            navigationId: widget.navigationId,
            surfaceCode: definition.code,
            sortOrder: index,
            isVisible: definition.defaultVisible,
          );
    }).toList();

    _surfaces.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  _SurfaceDefinition _definition(String code) {
    return _definitions.firstWhere((item) => item.code == code);
  }

  void _toggleSurface(int index, bool value) {
    setState(() {
      _surfaces[index] = _surfaces[index].copyWith(isVisible: value);
    });
  }

  void _reorderSurfaces(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final item = _surfaces.removeAt(oldIndex);
      _surfaces.insert(newIndex, item);

      _updateSortOrder();
    });
  }

  void _updateSortOrder() {
    for (var i = 0; i < _surfaces.length; i++) {
      _surfaces[i] = _surfaces[i].copyWith(sortOrder: i);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      _updateSortOrder();

      await widget.onSave(List.unmodifiable(_surfaces));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Navigation surfaces saved successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save surfaces: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _reset() {
    setState(_initializeSurfaces);
  }

  int get _visibleCount =>
      _surfaces.where((surface) => surface.isVisible).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation Surfaces'),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(theme),
                        const SizedBox(height: 24),
                        _buildSummary(theme),
                        const SizedBox(height: 24),
                        _buildSurfaceList(theme),
                        const SizedBox(height: 16),
                        Text(
                          'Drag and drop surfaces to change their display order.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildFooter(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Configure where this module appears',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose the navigation surfaces where this module should be visible. '
          'You can enable multiple surfaces and customize their order.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _summaryItem(
                theme,
                'Total surfaces',
                _surfaces.length.toString(),
                Icons.dashboard_outlined,
              ),
            ),
            const VerticalDivider(width: 24),
            Expanded(
              child: _summaryItem(
                theme,
                'Visible surfaces',
                _visibleCount.toString(),
                Icons.visibility_outlined,
              ),
            ),
            const VerticalDivider(width: 24),
            Expanded(
              child: _summaryItem(
                theme,
                'Hidden surfaces',
                (_surfaces.length - _visibleCount).toString(),
                Icons.visibility_off_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 10),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSurfaceList(ThemeData theme) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Available surfaces',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$_visibleCount of ${_surfaces.length} enabled',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _surfaces.length,
            onReorder: _reorderSurfaces,
            itemBuilder: (context, index) {
              final surface = _surfaces[index];
              final definition = _definition(surface.surfaceCode);

              return _buildSurfaceTile(theme, surface, definition, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSurfaceTile(
    ThemeData theme,
    CatalogNavigationSurface surface,
    _SurfaceDefinition definition,
    int index,
  ) {
    final colorScheme = theme.colorScheme;

    return Container(
      key: ValueKey(surface.surfaceCode),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Icon(
                Icons.drag_indicator,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                definition.icon,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
        title: Text(
          definition.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(definition.description),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              surface.isVisible ? 'Visible' : 'Hidden',
              style: theme.textTheme.bodySmall?.copyWith(
                color: surface.isVisible
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: surface.isVisible,
              onChanged: _isSaving
                  ? null
                  : (value) => _toggleSurface(index, value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: _isSaving ? null : _reset,
                child: const Text('Reset'),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurfaceDefinition {
  final String code;
  final String name;
  final String description;
  final IconData icon;
  final bool defaultVisible;

  const _SurfaceDefinition({
    required this.code,
    required this.name,
    required this.description,
    required this.icon,
    required this.defaultVisible,
  });
}
