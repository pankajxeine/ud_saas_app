import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'factory/entity_form_control_factory.dart';
import 'models/entity_meta.dart';
import 'models/field_meta.dart';
import 'registry/entity_field_widget_registry.dart';
import 'renderer/entity_form_renderer.dart';

import 'validation/entity_custom_validator_registry.dart';
import 'validation/entity_validation_factory.dart';
import 'validation/entity_validation_message_resolver.dart';

export 'widgets/form_meta_field.dart';

IconData _sectionIcon(String? iconName) {
  final name = iconName
      ?.trim()
      .toLowerCase()
      .replaceFirst('icons.', '')
      .replaceAll('-', '_')
      .replaceAll(' ', '_');

  return switch (name) {
    'home' => Icons.home_outlined,
    'person' || 'user' => Icons.person_outline,
    'people' || 'users' => Icons.people_outline,
    'settings' => Icons.settings_outlined,
    'phone' => Icons.phone_outlined,
    'email' || 'mail' => Icons.email_outlined,
    'lock' || 'security' => Icons.lock_outline,
    'list' => Icons.list_alt_outlined,
    'table' => Icons.table_chart_outlined,
    'search' => Icons.search,
    'calendar' => Icons.calendar_month_outlined,
    'description' || 'document' => Icons.description_outlined,
    'folder' => Icons.folder_outlined,
    'dashboard' => Icons.dashboard_outlined,
    'check' || 'done' => Icons.check_circle_outline,
    'star' => Icons.star_border,
    'warning' => Icons.warning_amber_outlined,
    'error' => Icons.error_outline,
    _ => Icons.circle_outlined,
  };
}

class AppFormSubmitResult {
  const AppFormSubmitResult({required this.isSuccess, required this.message});

  const AppFormSubmitResult.success(String message)
    : this(isSuccess: true, message: message);

  const AppFormSubmitResult.failure(String message)
    : this(isSuccess: false, message: message);

  final bool isSuccess;
  final String message;
}

class AppReactiveForm extends StatefulWidget {
  const AppReactiveForm({
    super.key,
    required this.meta,
    this.mode = EntityMode.create,
    this.initialData,
    this.registry,
    this.customValidators,
    this.onSubmit,
    this.onSubmitResult,
    this.onCancel,
    this.showBorder = true,
  }) : assert(onSubmit == null || onSubmitResult == null);

  final EntityMeta meta;
  final EntityMode mode;
  final Map<String, dynamic>? initialData;

  final EntityFieldWidgetRegistry? registry;

  /// Registry for application-specific custom validators.
  final EntityCustomValidatorRegistry? customValidators;

  /// Legacy submit handler for callbacks that don't return an API result.
  final Future<void> Function(Map<String, dynamic> data)? onSubmit;

  /// Submit handler that returns the parent API's success state and message.
  final Future<AppFormSubmitResult> Function(Map<String, dynamic> data)?
  onSubmitResult;

  /// Optional callback that adds a Cancel action to the form footer.
  final VoidCallback? onCancel;

  final bool showBorder;

  @override
  State<AppReactiveForm> createState() => _EntityReactiveFormState();
}

class _EntityReactiveFormState extends State<AppReactiveForm> {
  late FormGroup _form;
  late EntityFieldWidgetRegistry _registry;
  bool _isSubmitting = false;
  AppFormSubmitResult? _submitResult;

  @override
  void initState() {
    super.initState();

    _registry = widget.registry ?? EntityFieldWidgetRegistry();

    _createForm();
  }

  @override
  void didUpdateWidget(covariant AppReactiveForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.registry != widget.registry) {
      _registry = widget.registry ?? EntityFieldWidgetRegistry();
    }

    if (oldWidget.meta != widget.meta ||
        oldWidget.initialData != widget.initialData ||
        oldWidget.mode != widget.mode ||
        oldWidget.customValidators != widget.customValidators) {
      _createForm();
    }
  }

  /// Creates the form and attaches metadata-driven validators.
  void _createForm() {
    _form = EntityFormControlFactory.createFormGroup(
      fields: widget.meta.fields,
      initialData: widget.initialData,
      mode: widget.mode,
      validatorBuilder: _buildValidators,
      asyncValidatorBuilder: _buildAsyncValidators,
    );
  }

  /// Builds predefined and custom validators for a field.
  ///
  /// Group and array validators are attached by
  /// EntityFormControlFactory when it creates those controls.
  List<Validator<dynamic>> _buildValidators(FieldMeta<dynamic> field) {
    final rules = <String, dynamic>{
      ...field.validationRules,
      ...field.groupValidationRules,
      ...field.arrayValidationRules,
    };
    return EntityValidationFactory.buildValidators(
      rules,
      customValidators: widget.customValidators,
    );
  }

  List<AsyncValidator<dynamic>> _buildAsyncValidators(
    FieldMeta<dynamic> field,
  ) {
    return EntityValidationFactory.buildAsyncValidators(
      field.asyncValidationRules,
      customValidators: widget.customValidators,
    );
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.mode == EntityMode.view || _isSubmitting) return;

    _form.markAllAsTouched();
    _form.updateValueAndValidity();

    if (!_form.valid) {
      setState(() {});
      return;
    }

    final data = Map<String, dynamic>.from(_form.value);

    setState(() {
      _isSubmitting = true;
      _submitResult = null;
    });

    try {
      final result = widget.onSubmitResult == null
          ? null
          : await widget.onSubmitResult!(data);
      if (widget.onSubmitResult == null) {
        await widget.onSubmit?.call(data);
      }
      if (!mounted) return;
      setState(() => _submitResult = result);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _submitResult = AppFormSubmitResult.failure(error.toString()),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReactiveForm(
      formGroup: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFormLayout(),

          // Displays validation errors for fields, groups and arrays.
          EntityValidationSummary(fields: widget.meta.fields, form: _form),

          if (widget.mode != EntityMode.view) ...[
            const SizedBox(height: 16),
            _buildSubmitFooter(),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmitFooter() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final result = _submitResult;
    final statusColor = result == null
        ? null
        : result.isSuccess
        ? colors.primary
        : colors.error;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: result == null || result.message.trim().isEmpty
                ? const SizedBox.shrink()
                : Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Icon(
                          result.isSuccess
                              ? Icons.check_circle_outline
                              : Icons.error_outline,
                          size: 18,
                          color: statusColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            result.message,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          if (widget.onCancel != null) ...[
            TextButton(
              onPressed: _isSubmitting ? null : widget.onCancel,
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
          ],
          FilledButton.icon(
            onPressed: _isSubmitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              visualDensity: VisualDensity.compact,
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined, size: 18),
            label: Text(_isSubmitting ? 'Saving' : 'Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildFormLayout() {
    final sections = _sectionsForLayout;

    debugPrint("######widget.meta.formLayout : $widget.meta.formLayout");
    switch (widget.meta.formLayout) {
      case EntityFormLayoutMode.tabs:
        if (sections.isEmpty) {
          return _buildBasicLayout();
        }

        return DefaultTabController(
          length: sections.length,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: sections
                    .map((section) => Tab(text: section.title))
                    .toList(),
              ),
              SizedBox(
                height: _formTabsHeight(context),
                child: TabBarView(
                  children: sections
                      .map(
                        (section) => SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildSection(section),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        );

      case EntityFormLayoutMode.stepper:
        if (sections.isEmpty) {
          return _buildBasicLayout();
        }

        return _EntityFormStepper(
          sections: sections,
          builder: _buildSection,
          orientation: widget.meta.stepperOrientation,
        );

      case EntityFormLayoutMode.basic:
        return _buildBasicLayout();
    }
  }

  double _formTabsHeight(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final factor = size.width < 600
        ? .48
        : size.width < 1024
        ? .56
        : .64;
    final minimum = size.width < 600
        ? 260.0
        : size.width < 1024
        ? 340.0
        : 420.0;

    return (size.height * factor).clamp(minimum, 600.0).toDouble();
  }

  Widget _buildBasicLayout() {
    if (widget.meta.sections.isEmpty) {
      // No sections: render all fields in one page.
      return _buildFieldsCard(widget.meta.fields);
    }

    final sections = _sectionsForLayout;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections.map(_buildSection).toList(),
    );
  }

  List<EntityFormSection> get _sectionsForLayout {
    final sections = List<EntityFormSection>.from(widget.meta.sections);

    final sectionIds = sections.map((section) => section.id).toSet();

    debugPrint("Sections ids : $sectionIds");
    final hasUnassignedFields = widget.meta.fields.any((field) {
      final sectionId = field.section;

      return sectionId == null ||
          sectionId.trim().isEmpty ||
          !sectionIds.contains(sectionId);
    });

    if (hasUnassignedFields) {
      sections.add(
        const EntityFormSection(id: '__unassigned__', title: 'General'),
      );
    }

    return sections;
  }

  Widget _buildFieldsCard(List<FieldMeta<dynamic>> fields, {String? title}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: _formCardShape,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
            ],
            EntityFormRenderer(
              fields: fields,
              form: _form,
              mode: widget.mode,
              registry: _registry,
              responseData: widget.initialData,
            ),
          ],
        ),
      ),
    );
  }

  // List<EntityFormSection> get _sections {
  //   if (widget.meta.sections.isNotEmpty) return widget.meta.sections;
  //   return [EntityFormSection(id: 'default', title: widget.meta.entityName)];
  // }

  Widget _buildSection(EntityFormSection section) {
    final isBasicLayout = widget.meta.formLayout == EntityFormLayoutMode.basic;

    debugPrint("form layout section : $widget.meta.formLayout ");
    final fields = widget.meta.fields
        .where((field) {
          if (field.section == section.id) {
            return true;
          }

          // Include unassigned fields only in the basic layout.
          return (isBasicLayout && section.id == 'basic' ||
                  section.id == '__unassigned__') &&
              (field.section == null ||
                  field.section!.isEmpty ||
                  !widget.meta.sections.any(
                    (knownSection) => knownSection.id == field.section,
                  ));
        })
        .toList(growable: false);

    debugPrint("form layout section fields : $section.id $fields");
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: _formCardShape,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: EntityFormRenderer(
          fields: fields,
          form: _form,
          mode: widget.mode,
          registry: _registry,
          responseData: widget.initialData,
        ),
      ),
    );
  }

  ShapeBorder? get _formCardShape {
    if (widget.showBorder) return null;

    final themeShape = Theme.of(context).cardTheme.shape;
    if (themeShape is RoundedRectangleBorder) {
      return themeShape.copyWith(side: BorderSide.none);
    }

    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide.none,
    );
  }
}

class _EntityFormStepper extends StatefulWidget {
  const _EntityFormStepper({
    required this.sections,
    required this.builder,
    required this.orientation,
  });
  final List<EntityFormSection> sections;
  final Widget Function(EntityFormSection section) builder;
  final EntityFormStepperOrientation orientation;

  @override
  State<_EntityFormStepper> createState() => _EntityFormStepperState();
}

class _EntityFormStepperState extends State<_EntityFormStepper> {
  int currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final isHorizontal =
        widget.orientation == EntityFormStepperOrientation.horizontal;

    final stepper = Stepper(
      type: widget.orientation == EntityFormStepperOrientation.vertical
          ? StepperType.vertical
          : StepperType.horizontal,
      currentStep: currentStep,
      onStepContinue: currentStep < widget.sections.length - 1
          ? () => setState(() => currentStep++)
          : null,
      onStepCancel: currentStep > 0
          ? () => setState(() => currentStep--)
          : null,
      steps: widget.sections
          .map(
            (section) => Step(
              title: isHorizontal && isMobile
                  ? Icon(_sectionIcon(section.icon), size: 20)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_sectionIcon(section.icon), size: 18),
                        const SizedBox(width: 6),
                        Text(section.title),
                      ],
                    ),
              content: widget.builder(section),
              isActive: widget.sections.indexOf(section) <= currentStep,
            ),
          )
          .toList(),
    );

    return isHorizontal ? SizedBox(height: 600, child: stepper) : stepper;
  }
}

/// Displays validation messages recursively.
///
/// Handles:
/// - Primitive FormControl errors
/// - FormGroup errors
/// - Nested group fields
/// - FormArray errors
/// - Array item errors
class EntityValidationSummary extends StatelessWidget {
  const EntityValidationSummary({
    super.key,
    required this.fields,
    required this.form,
  });

  final List<FieldMeta<dynamic>> fields;
  final FormGroup form;

  @override
  Widget build(BuildContext context) {
    final messages = <String>[];

    for (final field in fields) {
      final control = form.controls[field.name];

      if (control == null) continue;

      _collectMessages(field: field, control: control, messages: messages);
    }

    if (messages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: messages
            .map(
              (message) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(message),
              ),
            )
            .toList(),
      ),
    );
  }

  void _collectMessages({
    required FieldMeta<dynamic> field,
    required AbstractControl<dynamic> control,
    required List<String> messages,
  }) {
    // Resolve errors attached to this control itself.
    messages.addAll(
      EntityValidationMessageResolver.resolveAll(
        field: field,
        control: control,
      ),
    );

    // Recursively resolve nested FormGroup fields.
    if (control is FormGroup) {
      for (final childField in field.fields) {
        final childControl = control.controls[childField.name];

        if (childControl == null) continue;

        _collectMessages(
          field: childField,
          control: childControl,
          messages: messages,
        );
      }
    }

    // Resolve FormArray errors and item-level errors.
    if (control is FormArray && field.itemMeta != null) {
      for (final itemControl in control.controls) {
        _collectMessages(
          field: field.itemMeta!,
          control: itemControl,
          messages: messages,
        );
      }
    }
  }
}
