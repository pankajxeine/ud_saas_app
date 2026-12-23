import 'package:material_ui/material_ui.dart';

class ClientTenantAssignmentPage extends StatefulWidget {
  const ClientTenantAssignmentPage({
    super.key,
    required this.clientId,
    required this.tenants,
    required this.initialIds,
    required this.onSave,
  });
  final String clientId;
  final List<({String id, String name})> tenants;
  final Set<String> initialIds;
  final ValueChanged<Set<String>> onSave;
  @override
  State<ClientTenantAssignmentPage> createState() =>
      _ClientTenantAssignmentPageState();
}

class _ClientTenantAssignmentPageState
    extends State<ClientTenantAssignmentPage> {
  late Set<String> selected;
  @override
  void initState() {
    super.initState();
    selected = {...widget.initialIds};
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Client tenant access')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('OAuth client: ${widget.clientId}'),
        ...widget.tenants.map(
          (t) => CheckboxListTile(
            value: selected.contains(t.id),
            title: Text(t.name),
            subtitle: Text(t.id),
            onChanged: (v) => setState(() {
              if (v == true) {
                selected.add(t.id);
              } else {
                selected.remove(t.id);
              }
            }),
          ),
        ),
        FilledButton(
          onPressed: () => widget.onSave(selected),
          child: const Text('Save assignments'),
        ),
      ],
    ),
  );
}
