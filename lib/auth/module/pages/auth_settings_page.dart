import 'package:material_ui/material_ui.dart';

class AuthSettingsPage extends StatelessWidget {
  const AuthSettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Authentication Settings')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.token),
          title: Text('OAuth / OIDC'),
          subtitle: Text(
            'Issuer, public client ID, redirect URI, scopes and API audience are configured through AuthConfig.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.refresh),
          title: Text('Refresh tokens'),
          subtitle: Text(
            'Rotation and reuse detection are enforced by Auth Service.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.security),
          title: Text('MFA policies'),
          subtitle: Text(
            'Manage enrollment and enforcement in IAM administration.',
          ),
        ),
        ListTile(
          leading: Icon(Icons.hub),
          title: Text('SSO connections'),
          subtitle: Text(
            'Configure external providers. Provider secrets must only be written through protected server APIs.',
          ),
        ),
      ],
    ),
  );
}
