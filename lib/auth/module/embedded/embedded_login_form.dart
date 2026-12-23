import 'package:material_ui/material_ui.dart';

import '../../../tenant/model/tenant_config.dart';
import 'embedded_login_client.dart';

/// Flutter-rendered first-party login form. The auth service remains the
/// authority for password verification, MFA, authorization codes, and tokens.
class EmbeddedLoginForm extends StatefulWidget {
  const EmbeddedLoginForm({
    super.key,
    required this.config,
    required this.client,
    required this.onAuthorized,
  });

  final TenantConfig config;
  final EmbeddedLoginClient client;
  final ValueChanged<Uri> onAuthorized;

  @override
  State<EmbeddedLoginForm> createState() => _EmbeddedLoginFormState();
}

class _EmbeddedLoginFormState extends State<EmbeddedLoginForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _mfa = TextEditingController();
  bool _mfaRequired = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _mfa.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Username and password are required.');
      return;
    }
    await _run(
      () => widget.client.login(
        config: widget.config,
        username: _username.text,
        password: _password.text,
      ),
    );
  }

  Future<void> _submitMfa() async {
    if (_mfa.text.trim().length < 6) {
      setState(() => _error = 'Enter a valid authenticator code.');
      return;
    }
    await _run(() => widget.client.verifyMfa(code: _mfa.text));
  }

  Future<void> _run(Future<EmbeddedLoginResult> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await action();
      if (!mounted) return;
      if (result case EmbeddedLoginAuthorized(:final callbackUri)) {
        widget.onAuthorized(callbackUri);
      } else if (result case EmbeddedLoginMfaRequired(:final message)) {
        setState(() {
          _mfaRequired = true;
          _error = message;
        });
      }
    } catch (error) {
      if (mounted)
        setState(
          () => _error = error.toString().replaceFirst('Bad state: ', ''),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.config.tenantName,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 18),
      if (_mfaRequired)
        TextField(
          controller: _mfa,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Authenticator code'),
        )
      else ...[
        TextField(
          controller: _username,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email or username'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
      const SizedBox(height: 18),
      FilledButton(
        onPressed: _busy ? null : (_mfaRequired ? _submitMfa : _submit),
        child: _busy
            ? const CircularProgressIndicator()
            : Text(_mfaRequired ? 'Verify and continue' : 'Sign in'),
      ),
    ],
  );
}
