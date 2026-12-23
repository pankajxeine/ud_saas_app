import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_admin_bloc.dart';
import 'admin_resource_page.dart';

class AuthAdminShell extends StatelessWidget {
  const AuthAdminShell({super.key});
  static const resources = <(String, String, IconData)>[
    ('applications', 'Applications', Icons.apps),
    ('tenants', 'Tenants', Icons.domain),
    ('clients', 'OAuth Clients', Icons.key),
    ('users', 'Users', Icons.people),
    ('memberships', 'Memberships', Icons.groups),
    ('roles', 'Roles', Icons.admin_panel_settings),
    ('permissions', 'Permissions', Icons.verified_user),
    ('sso-connections', 'SSO Connections', Icons.hub),
    ('mfa-policies', 'MFA Policies', Icons.security),
    ('audit-events', 'Audit Events', Icons.history),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Auth Service IAM')),
    body: LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 760)
          return ListView(
            children: resources
                .map(
                  (r) => ListTile(
                    leading: Icon(r.$3),
                    title: Text(r.$2),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminResourcePage(resource: r.$1, title: r.$2),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        return Row(
          children: [
            SizedBox(
              width: 250,
              child: ListView(
                children: resources
                    .map(
                      (r) => ListTile(
                        leading: Icon(r.$3),
                        title: Text(r.$2),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminResourcePage(resource: r.$1, title: r.$2),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const VerticalDivider(width: 1),
            const Expanded(
              child: Center(child: Text('Select an IAM resource.')),
            ),
          ],
        );
      },
    ),
  );
}
