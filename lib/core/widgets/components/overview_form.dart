import 'package:material_ui/material_ui.dart';

import 'package:ud_sass_app/core/forms/forms.dart';
import 'package:ud_sass_app/core/forms/models/entity_meta.dart';

import 'content_workspace.dart';

class OverviewFormWidget extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;

  final EntityMeta meta;

  final Map<String, dynamic> initialData;
  final Map<String, dynamic> createInitialData;

  final Future<void> Function(Map<String, dynamic> payload, EntityMode mode)?
  onSubmit;

  final bool showEditButton;
  final bool showAddButton;

  final String editLabel;
  final String addLabel;
  final String cancelLabel;

  final String? formIdentity;

  final bool showBorder;
  final EdgeInsetsGeometry padding;

  final EntityMode initialMode;

  const OverviewFormWidget({
    super.key,
    required this.title,
    required this.meta,
    required this.initialData,
    this.subtitle,
    this.icon = Icons.info_outline,
    this.createInitialData = const {},
    this.onSubmit,
    this.showEditButton = true,
    this.showAddButton = false,
    this.editLabel = 'Edit',
    this.addLabel = 'Add',
    this.cancelLabel = 'Cancel',
    this.formIdentity,
    this.showBorder = false,
    this.padding = const EdgeInsets.all(16),
    this.initialMode = EntityMode.view,
  });

  @override
  State<OverviewFormWidget> createState() => _OverviewFormWidgetState();
}

class _OverviewFormWidgetState extends State<OverviewFormWidget> {
  late EntityMode _mode;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  bool get _isView => _mode == EntityMode.view;
  bool get _isCreate => _mode == EntityMode.create;

  void _changeMode(EntityMode mode) {
    if (_submitting) return;

    setState(() {
      _mode = mode;
    });
  }

  Future<void> _handleSubmit(Map<String, dynamic> payload) async {
    if (widget.onSubmit == null || _submitting) return;

    setState(() => _submitting = true);

    try {
      await widget.onSubmit!(payload, _mode);

      if (!mounted) return;

      // Return to view only after successful completion.
      setState(() {
        _mode = EntityMode.view;
      });
    } catch (error) {
      rethrow;
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentWorkspace(
      title: widget.title,
      subtitle: widget.subtitle,
      icon: widget.icon,
      padding: widget.padding,
      headerAction: _buildHeaderActions(),
      expandContent: true,
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            AppReactiveForm(
              key: ValueKey('${widget.formIdentity ?? widget.title}-$_mode'),
              meta: widget.meta,
              mode: _mode,
              showBorder: widget.showBorder,
              initialData: _isCreate
                  ? widget.createInitialData
                  : widget.initialData,
              onSubmit: _handleSubmit,
            ),

            if (_submitting)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x22000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderActions() {
    if (_isView) {
      return Wrap(
        spacing: 8,
        children: [
          if (widget.showAddButton)
            OutlinedButton.icon(
              onPressed: () => _changeMode(EntityMode.create),
              icon: const Icon(Icons.add, size: 18),
              label: Text(widget.addLabel),
            ),

          if (widget.showEditButton)
            FilledButton.tonalIcon(
              onPressed: () => _changeMode(EntityMode.edit),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(widget.editLabel),
            ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: _submitting ? null : () => _changeMode(EntityMode.view),
      icon: const Icon(Icons.close, size: 18),
      label: Text(widget.cancelLabel),
    );
  }
}
