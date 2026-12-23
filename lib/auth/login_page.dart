import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ud_sass_app/auth/core/bloc/auth_bloc.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_event.dart';
import 'package:ud_sass_app/auth/core/bloc/auth_state.dart';

import 'package:ud_sass_app/di/injection.dart';
import 'package:ud_sass_app/tenant/model/tenant_config.dart';
import 'package:ud_sass_app/tenant/repository/tenant_config_repository.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.returnTo});
  final String? returnTo;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mfaController = TextEditingController();

  TenantConfig? _tenantConfig;

  bool _loadingConfig = true;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadTenantConfig();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _mfaController.dispose();
    super.dispose();
  }

  String _getPostLoginRoute() {
    print("_getPostLoginRoute route to page");
    final value = widget.returnTo;

    if (value == null || value.isEmpty) {
      return '/dashboard';
    }

    final uri = Uri.tryParse(value);

    if (uri == null ||
        !value.startsWith('/') ||
        value.startsWith('//') ||
        uri.hasAuthority ||
        uri.hasScheme ||
        uri.path == '/login' ||
        uri.path == '/auth/callback') {
      return '/dashboard';
    }

    return value;
  }

  Future<void> _loadTenantConfig() async {
    if (mounted) {
      setState(() {
        _loadingConfig = true;
      });
    }

    try {
      final config = await sl<TenantConfigRepository>().load();

      if (!mounted) return;

      setState(() {
        _tenantConfig = config;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load workspace configuration: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingConfig = false;
        });
      }
    }
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email or username';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }

    return null;
  }

  String? _validateMfa(String? value) {
    if (value == null || value.trim().length < 6) {
      return 'Enter a valid verification code';
    }

    return null;
  }

  void _submitCredentials() {
    if (!_formKey.currentState!.validate()) return;

    final config = _tenantConfig;
    if (config == null) return;

    FocusScope.of(context).unfocus();

    context.read<AuthBloc>().add(
      AuthCredentialsLoginRequested(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        tenantHint: config.tenantId,
      ),
    );
  }

  void _verifyMfa() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthBloc>().add(AuthMfaRequested(_mfaController.text.trim()));
  }

  void _startSso(String provider) {
    final config = _tenantConfig;
    if (config == null) return;

    context.read<AuthBloc>().add(
      AuthSsoRequested(provider, tenantHint: config.tenantId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: BlocConsumer<AuthBloc, AuthState>(
                    listener: (context, state) {
                      print(
                        "**********login state $state.status $state.message **",
                      );
                      if (state.status == AuthStatus.authenticated) {
                        context.go(_getPostLoginRoute());
                        return;
                      }

                      if (state.status == AuthStatus.mfaRequired) {
                        _mfaController.clear();
                      }
                    },
                    builder: (context, state) {
                      final busy = state.status == AuthStatus.loading;

                      final mfaRequired =
                          state.status == AuthStatus.mfaRequired;

                      final config = _tenantConfig;

                      return Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),

                            const SizedBox(height: 20),

                            Text(
                              mfaRequired
                                  ? 'Verify your identity'
                                  : 'Welcome back',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              mfaRequired
                                  ? (state.mfaMessage ??
                                        'Enter your authenticator code.')
                                  : 'Sign in securely to continue.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),

                            const SizedBox(height: 24),

                            if (_loadingConfig)
                              const Center(child: CircularProgressIndicator())
                            else if (config == null)
                              Column(
                                children: [
                                  const Text(
                                    'Unable to identify your workspace.',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: _loadTenantConfig,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Reload workspace'),
                                  ),
                                ],
                              )
                            else ...[
                              Text(
                                config.tenantName,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),

                              const SizedBox(height: 4),

                              Text(
                                'Application: ${config.applicationId}',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),

                              const SizedBox(height: 24),

                              if (!mfaRequired) ...[
                                TextFormField(
                                  controller: _usernameController,
                                  enabled: !busy,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.username],
                                  textInputAction: TextInputAction.next,
                                  validator: _validateUsername,
                                  decoration: const InputDecoration(
                                    labelText: 'Email or username',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                ),

                                const SizedBox(height: 16),

                                TextFormField(
                                  controller: _passwordController,
                                  enabled: !busy,
                                  obscureText: _obscurePassword,
                                  autofillHints: const [AutofillHints.password],
                                  textInputAction: TextInputAction.done,
                                  validator: _validatePassword,
                                  onFieldSubmitted: (_) => _submitCredentials(),
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                              ] else
                                TextFormField(
                                  controller: _mfaController,
                                  enabled: !busy,
                                  autofocus: true,
                                  keyboardType: TextInputType.number,
                                  maxLength: 8,
                                  textInputAction: TextInputAction.done,
                                  validator: _validateMfa,
                                  onFieldSubmitted: (_) => _verifyMfa(),
                                  decoration: const InputDecoration(
                                    labelText: 'Authenticator code',
                                    prefixIcon: Icon(
                                      Icons.verified_user_outlined,
                                    ),
                                  ),
                                ),

                              if (state.message != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  state.message!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 20),

                              FilledButton(
                                onPressed: busy
                                    ? null
                                    : mfaRequired
                                    ? _verifyMfa
                                    : _submitCredentials,
                                child: busy
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        mfaRequired
                                            ? 'Verify and sign in'
                                            : 'Sign in',
                                      ),
                              ),

                              if (!mfaRequired) ...[
                                const SizedBox(height: 20),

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

                                const SizedBox(height: 16),

                                OutlinedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _startSso('google'),
                                  icon: const Icon(
                                    Icons.account_circle_outlined,
                                  ),
                                  label: const Text('Continue with Google'),
                                ),

                                const SizedBox(height: 10),

                                OutlinedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _startSso('microsoft'),
                                  icon: const Icon(Icons.business_outlined),
                                  label: const Text('Continue with Microsoft'),
                                ),
                              ] else
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () {
                                          context.read<AuthBloc>().add(
                                            AuthStarted(),
                                          );
                                        },
                                  child: const Text('Back to sign in'),
                                ),
                            ],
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
}
