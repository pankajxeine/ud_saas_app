import 'package:material_ui/material_ui.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';

class ModuleRecord {
  final String id;
  final String name;
  final String code;
  final String description;
  final String application;
  final String version;
  final String status;
  final IconData icon;
  final Color? color;

  const ModuleRecord({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.application,
    required this.version,
    required this.status,
    this.icon = Icons.widgets_outlined,
    this.color,
  });
}

class MetadataModulesPage extends StatefulWidget {
  final List<ModuleRecord> modules;

  final ValueChanged<ModuleRecord>? onEdit;
  final ValueChanged<ModuleRecord>? onModuleSelected;

  const MetadataModulesPage({
    super.key,
    required this.modules,
    this.onEdit,
    this.onModuleSelected,
  });

  @override
  State<MetadataModulesPage> createState() => _MetadataModulesPageState();
}

class _MetadataModulesPageState extends State<MetadataModulesPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  ModuleRecord? _selectedModule;

  List<ModuleRecord> get filteredModules {
    if (_searchQuery.isEmpty) return widget.modules;

    return widget.modules.where((module) {
      return module.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          module.code.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    if (widget.modules.isNotEmpty) {
      _selectedModule = widget.modules.first;
    }
  }

  @override
  void didUpdateWidget(covariant MetadataModulesPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.modules != oldWidget.modules) {
      final selectedId = _selectedModule?.id;

      _selectedModule = widget.modules.cast<ModuleRecord?>().firstWhere(
        (module) => module?.id == selectedId,
        orElse: () => widget.modules.isEmpty ? null : widget.modules.first,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectModule(ModuleRecord module) {
    setState(() {
      _selectedModule = module;
    });

    widget.onModuleSelected?.call(module);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 750;

        if (isDesktop) {
          return _buildDesktopLayout(context);
        }

        return _buildMobileLayout(context);
      },
    );
  }

  // ============================================================
  // DESKTOP LAYOUT
  // ============================================================

  Widget _buildDesktopLayout(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surfaceContainerLowest,
      child: Row(
        children: [
          // LEFT PANEL
          SizedBox(width: 310, child: _buildModuleList(context)),

          VerticalDivider(width: 1, thickness: 1, color: theme.dividerColor),

          // RIGHT PANEL
          Expanded(
            child: _selectedModule == null
                ? _buildEmptyDetails(context)
                : _buildModuleDetails(context, _selectedModule!),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MOBILE LAYOUT
  // ============================================================

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _buildMobileHeader(context),

        Expanded(
          child: _selectedModule == null
              ? _buildModuleList(context)
              : _buildModuleDetails(context, _selectedModule!),
        ),
      ],
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: theme.colorScheme.surface,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _showModuleSheet,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.widgets_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedModule?.name ?? 'Select Module',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${widget.modules.length} modules',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Browse modules',
            onPressed: _showModuleSheet,
            icon: const Icon(Icons.menu_open),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MODULE LIST PANEL
  // ============================================================

  Widget _buildModuleList(BuildContext context) {
    final theme = Theme.of(context);
    final modules = filteredModules;

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          // LIST HEADER
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Modules',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _countBadge(widget.modules.length),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Add Module',
                      onPressed: () {
                        // Open add module page.
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // SEARCH
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search modules...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLowest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  '${modules.length} modules found',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: theme.dividerColor),

          // MODULE ITEMS
          Expanded(
            child: modules.isEmpty
                ? const PageStateView(
                    type: PageStateType.empty,
                    title: 'No modules found',
                    message: 'No modules are available for this workspace.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: modules.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 5),
                    itemBuilder: (context, index) {
                      final module = modules[index];

                      return _buildModuleItem(context, module);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MODULE ITEM
  // ============================================================

  Widget _buildModuleItem(BuildContext context, ModuleRecord module) {
    final theme = Theme.of(context);

    final selected = _selectedModule?.id == module.id;

    final color = module.color ?? theme.colorScheme.primary;

    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _selectModule(module),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.4),
                  )
                : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(module.icon, size: 20, color: color),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      module.code,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              if (selected)
                Icon(
                  Icons.check_circle,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MODULE DETAILS PANEL
  // ============================================================

  Widget _buildModuleDetails(BuildContext context, ModuleRecord module) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          // DETAILS HEADER
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Module Details',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Catalog / Modules / ${module.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => widget.onEdit?.call(module),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'More options',
                  onPressed: () {},
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: theme.dividerColor),

          // DETAILS CONTENT
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverview(context, module),

                  const SizedBox(height: 20),

                  _buildInformation(context, module),

                  const SizedBox(height: 20),

                  _buildDescription(context, module),

                  const SizedBox(height: 20),

                  _buildAdditionalInfo(context, module),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // OVERVIEW
  // ============================================================

  Widget _buildOverview(BuildContext context, ModuleRecord module) {
    final theme = Theme.of(context);

    final color = module.color ?? theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(module.icon, size: 32, color: color),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        module.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _statusBadge(context, module.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${module.code}  •  ${module.id}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BASIC INFORMATION
  // ============================================================

  Widget _buildInformation(BuildContext context, ModuleRecord module) {
    return _sectionCard(
      context,
      title: 'Basic Information',
      icon: Icons.info_outline,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 600 ? 2 : 1;

          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: columns,
            childAspectRatio: columns == 2 ? 4.5 : 5.5,
            crossAxisSpacing: 20,
            mainAxisSpacing: 15,
            children: [
              _infoItem('Module Name', module.name),
              _infoItem('Module Code', module.code),
              _infoItem('Application', module.application),
              _infoItem('Current Version', module.version),
              _infoItem('Module ID', module.id),
              _infoItem('Status', module.status),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // DESCRIPTION
  // ============================================================

  Widget _buildDescription(BuildContext context, ModuleRecord module) {
    return _sectionCard(
      context,
      title: 'Description',
      icon: Icons.description_outlined,
      child: Text(
        module.description.isEmpty
            ? 'No description available.'
            : module.description,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  // ============================================================
  // ADDITIONAL INFORMATION
  // ============================================================

  Widget _buildAdditionalInfo(BuildContext context, ModuleRecord module) {
    return _sectionCard(
      context,
      title: 'Module Configuration',
      icon: Icons.settings_outlined,
      child: Column(
        children: [
          _infoRow('Module Code', module.code),
          const Divider(),
          _infoRow('Version', module.version),
          const Divider(),
          _infoRow('Application', module.application),
          const Divider(),
          _infoRow('Status', module.status),
        ],
      ),
    );
  }

  // ============================================================
  // REUSABLE SECTION CARD
  // ============================================================

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 10),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  // ============================================================
  // INFORMATION ITEM
  // ============================================================

  Widget _infoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS BADGE
  // ============================================================

  Widget _statusBadge(BuildContext context, String status) {
    final theme = Theme.of(context);

    final active = status.toLowerCase() == 'active';

    final color = active ? Colors.green : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _countBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  // ============================================================
  // MOBILE MODULE BOTTOM SHEET
  // ============================================================

  void _showModuleSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.80,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select Module',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    autofocus: false,
                    decoration: const InputDecoration(
                      hintText: 'Search modules...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: ListView.builder(
                    itemCount: filteredModules.length,
                    itemBuilder: (context, index) {
                      final module = filteredModules[index];

                      return ListTile(
                        leading: Icon(
                          module.icon,
                          color:
                              module.color ??
                              Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(module.name),
                        subtitle: Text(module.code),
                        trailing: _selectedModule?.id == module.id
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : null,
                        onTap: () {
                          _selectModule(module);
                          Navigator.pop(sheetContext);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyDetails(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.widgets_outlined, size: 50),
          SizedBox(height: 12),
          Text('Select a module to view details'),
        ],
      ),
    );
  }
}
