import 'package:material_ui/material_ui.dart';

import 'package:ud_sass_app/core/forms/models/entity_meta.dart';
import 'package:ud_sass_app/core/widgets/components/overview_form.dart';
import 'package:ud_sass_app/core/widgets/components/page_state_view.dart';
import '../../../utils/utils.dart';
import '../config/catalog_module_form_meta.dart';

class ModuleNavigationWidget extends StatelessWidget {
  final JsonMap? navigation;
  final VoidCallback? onCreate;
  final VoidCallback? onEdit;

  const ModuleNavigationWidget({
    super.key,
    required this.navigation,
    this.onCreate,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasNavigation = navigation != null && navigation!.isNotEmpty;
    final formData = _formData;

    return !hasNavigation
        ? PageStateView(icon: Icons.error_outline, title: 'No Record Found')
        : OverviewFormWidget(
            title: 'Navigation Overview',
            subtitle: 'navigation configuration and general information',
            icon: Icons.apps_outlined,
            formIdentity: navigation?['navigationId'],
            meta: moduleNavigationFormMeta,
            initialData: formData,

            showEditButton: true,
            showAddButton: false,

            onSubmit: (payload, mode) async {
              print("payload data : $payload");
              if (mode == EntityMode.edit) {
                // context.read<CatalogBloc>().add(
                //   SaveModule(payload, id: module.moduleId),
                // );

                // Important: this only dispatches the event.
                // It does not await the API request.
              }
            },
          );
  }

  Map<String, dynamic> get _formData {
    final data = Map<String, dynamic>.from(navigation ?? const {});

    // The form metadata calls this array `surfaces`, while the API returns
    // the association using its generated association name.
    if (data['surfaces'] is! Iterable) {
      final surfaces =
          data['catalogNavigationSurface'] ??
          data['catalog_navigation_surface'] ??
          data['navigationSurfaces'];

      if (surfaces is Iterable) {
        data['surfaces'] = surfaces.toList(growable: false);
      }
    }

    return data;
  }
}
