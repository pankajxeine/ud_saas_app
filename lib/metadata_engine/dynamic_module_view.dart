import 'package:material_ui/material_ui.dart';
import '../core/widgets/components/page_state_view.dart';

import 'dynamic_module_page.dart';

/// Compatibility wrapper with no catalog BLoC or reload side effects.
class DynamicModulesView extends StatelessWidget {
  const DynamicModulesView({super.key, required this.selectedModuleId});

  final String? selectedModuleId;

  @override
  Widget build(BuildContext context) {
    final moduleId = selectedModuleId;
    if (moduleId == null || moduleId.isEmpty) {
      return const PageStateView(
        type: PageStateType.error,
        title: 'Module metadata is missing',
        message: 'A valid module metadata ID is required.',
      );
    }
    return DynamicModulesPage(
      key: ValueKey('dynamic-module-$moduleId'),
      moduleMetaId: moduleId,
    );
  }
}
