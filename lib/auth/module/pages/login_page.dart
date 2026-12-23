import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/bloc/auth_bloc.dart';
import '../../core/bloc/auth_event.dart';
import '../../core/bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _tenant = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _mfa = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _tenant.dispose();
    _username.dispose();
    _password.dispose();
    _mfa.dispose();
    super.dispose();
  }

  String? get _tenantHint =>
      _tenant.text.trim().isEmpty ? null : _tenant.text.trim();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: BlocConsumer<AuthBloc, AuthState>(
                    listener: (context, state) {
                      if (state.status == AuthStatus.authenticated) {
                        /* Router auth redirect handles navigation. */
                      }
                    },
                    builder: (context, state) {
                      final busy = state.status == AuthStatus.loading;
                      final mfa = state.status == AuthStatus.mfaRequired;
                      return Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.admin_panel_settings_outlined,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              mfa ? 'Verify your identity' : 'Welcome back',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              mfa
                                  ? (state.mfaMessage ??
                                        'Enter the code from your authenticator app.')
                                  : 'Sign in securely to continue.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),
                            if (!mfa) ...[
                              TextFormField(
                                controller: _tenant,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Organization / tenant',
                                  prefixIcon: Icon(Icons.domain_outlined),
                                  hintText: 'Tenant name or domain',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _username,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.username],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Email or username',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Enter your email or username'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submit(context),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Enter your password'
                                    : null,
                              ),
                            ] else ...[
                              TextFormField(
                                controller: _mfa,
                                autofocus: true,
                                keyboardType: TextInputType.number,
                                maxLength: 8,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _verifyMfa(context),
                                decoration: const InputDecoration(
                                  labelText: 'Authenticator code',
                                  prefixIcon: Icon(
                                    Icons.verified_user_outlined,
                                  ),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().length < 6)
                                    ? 'Enter your verification code'
                                    : null,
                              ),
                            ],
                            if (state.message != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                state.message!,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: busy
                                  ? null
                                  : () => mfa
                                        ? _verifyMfa(context)
                                        : _submit(context),
                              child: busy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      mfa ? 'Verify and sign in' : 'Sign in',
                                    ),
                            ),
                            if (!mfa) ...[
                              const SizedBox(height: 18),
                              Row(
                                children: const [
                                  Expanded(child: Divider()),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text('OR'),
                                  ),
                                  Expanded(child: Divider()),
                                ],
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => context.read<AuthBloc>().add(
                                        AuthSsoRequested(
                                          'google',
                                          tenantHint: _tenantHint,
                                        ),
                                      ),
                                icon: const Icon(Icons.account_circle_outlined),
                                label: const Text('Continue with Google'),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => context.read<AuthBloc>().add(
                                        AuthSsoRequested(
                                          'microsoft',
                                          tenantHint: _tenantHint,
                                        ),
                                      ),
                                icon: const Icon(Icons.business_outlined),
                                label: const Text('Continue with Microsoft'),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Your organization may provide additional sign-in methods.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                            ] else
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () {
                                        _mfa.clear();
                                        context.read<AuthBloc>().add(
                                          AuthStarted(),
                                        );
                                      },
                                child: const Text('Cancel sign-in'),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthCredentialsLoginRequested(
        username: _username.text.trim(),
        password: _password.text,
        tenantHint: _tenantHint,
      ),
    );
  }

  void _verifyMfa(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(AuthMfaRequested(_mfa.text.trim()));
  }
}
