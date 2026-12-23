import 'package:material_ui/material_ui.dart';

import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/components/app_filter_sheet.dart';
import 'package:ud_sass_app/core/widgets/components/content_workspace.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import 'package:ud_sass_app/core/widgets/list/entity_card.dart';
import 'package:ud_sass_app/core/widgets/list/entity_model.dart';
import 'package:ud_sass_app/core/widgets/list/entity_list_content.dart';
import '../../../utils/utils.dart';
import '../config/catalog_module_form_meta.dart';

class ModuleFeaturesWidget extends StatefulWidget {
  final List<JsonMap> features;
  final VoidCallback? onCreate;
  final ValueChanged<JsonMap>? onEdit;

  const ModuleFeaturesWidget({
    super.key,
    required this.features,
    this.onCreate,
    this.onEdit,
  });

  @override
  State<ModuleFeaturesWidget> createState() => _ModuleFeaturesWidgetState();
}

class _ModuleFeaturesWidgetState extends State<ModuleFeaturesWidget> {
  bool _editorOpen = false;
  EntityMode _editorMode = EntityMode.create;
  JsonMap? _editingFeature;

  void _openCreate() {
    widget.onCreate?.call();
    setState(() {
      _editorMode = EntityMode.create;
      _editingFeature = null;
      _editorOpen = true;
    });
  }

  void _openEdit(JsonMap feature) {
    widget.onEdit?.call(feature);
    setState(() {
      _editorMode = EntityMode.edit;
      _editingFeature = Map<String, dynamic>.from(feature);
      _editorOpen = true;
    });
  }

  void _closeEditor() {
    if (mounted) setState(() => _editorOpen = false);
  }

  Widget build(BuildContext context) {
    final mainContent = ContentWorkspace(
      title: 'Features',
      subtitle: '${widget.features.length} features configured',
      icon: Icons.extension_outlined,
      expandContent: true,
      headerAction: FilledButton.icon(
        onPressed: _openCreate,
        icon: const Icon(Icons.add, size: 17),
        label: const Text('Add Feature'),
      ),
      child: widget.features.isEmpty
          ? PageStateView(
              type: PageStateType.empty,
              title: 'No features available',
              message: 'There are no features in this module yet.',
              action: FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Add Feature'),
              ),
            )
          : EntityListContent<JsonMap>(
              items: widget.features,
              emptyTitle: 'No Features found',
              emptyMessage: 'Create your first feature.',
              maxGridColumns: 3,
              gridItemHeight: 170,
              itemBuilder: (context, feature, layout) {
                return _FeatureCard(
                  feature: feature,
                  onEdit: () => _openEdit(feature),
                );
              },
            ),
    );

    return AppFilterSheet(
      mainContent: mainContent,
      open: _editorOpen,
      onClose: _closeEditor,
      title: _editorMode == EntityMode.create
          ? 'Add module feature'
          : 'Edit module feature',
      contentIdentity: 'module-feature-editor',
      mode: AppFilterSheetMode.auto,
      width: 420,
      child: AppReactiveForm(
        key: ValueKey(
          '${_editorMode.name}-${_editingFeature?['feature_id'] ?? 'new'}',
        ),
        meta: moduleFeatureFormMeta,
        mode: _editorMode,
        initialData: _editingFeature ?? const {},
        onCancel: _closeEditor,
        onSubmit: (data) async {
          // The parent owns persistence; closing here keeps the sheet reusable
          // for both create and edit flows.
          _closeEditor();
        },
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final JsonMap feature;
  final VoidCallback? onEdit;

  const _FeatureCard({required this.feature, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final metadata = <EntityMetadata>[
      EntityMetadata(label: feature['feature_code'], icon: Icons.code_outlined),
    ];

    return EntityCard<JsonMap>(
      item: feature,
      title: feature['name'],
      subtitle: feature['kind'],
      description: feature['description'],
      icon: Icons.widgets_outlined,
      status: feature['isActive'] ? EntityStatus.active : EntityStatus.inactive,
      metadata: metadata,
      layout: EntityCardLayout.grid,
      onEdit: onEdit,
      onTap: () {
        // Navigate to module detail using module.moduleId.
      },
    );
  }
}
