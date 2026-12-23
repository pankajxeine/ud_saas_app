import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/di/injection.dart';
import 'package:ud_sass_app/core/config/environment.dart';
import '../../auth/module/embedded/embedded_login_client.dart';
import '../../auth/module/embedded/embedded_login_form.dart';

/// Loads public tenant configuration before starting OIDC Authorization Code + PKCE.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TenantConfig? _tenantConfig;
  String? _error;
  bool _loadingConfig = true;
  bool _startingLogin = false;

  // bool get _embeddedLogin => ProfileConstants.authEmbeddedLogin;
  bool get _embeddedLogin => true;

  @override
  void initState() {
    super.initState();
    _loadTenantConfig();
  }

  Future<void> _loadTenantConfig() async {
    setState(() {
      _loadingConfig = true;
      _error = null;
    });
    try {
      final config = await sl<TenantConfigRepository>().load();
      if (mounted) setState(() => _tenantConfig = config);
    } catch (error) {
      if (mounted)
        setState(
          () => _error = 'Unable to load workspace configuration: $error',
        );
    } finally {
      if (mounted) setState(() => _loadingConfig = false);
    }
  }

  Future<void> _login() async {
    final config = _tenantConfig;
    if (config == null) return;
    setState(() => _startingLogin = true);
    try {
      await context.read<AuthLoginBloc>().service.startOidcLogin(config);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _startingLogin = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    print("_embeddedLogin : $_embeddedLogin");
    final theme = Theme.of(context);
    final config = _tenantConfig;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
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
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _embeddedLogin
                            ? 'Sign in securely in this application.'
                            : 'Continue to the secure workspace sign-in page.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      if (_error != null) ...[
                        Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (config != null) ...[
                        Text(
                          config.tenantName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Application: ${config.clientId}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_loadingConfig)
                        const Center(child: CircularProgressIndicator())
                      else if (config == null)
                        OutlinedButton.icon(
                          onPressed: _loadTenantConfig,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reload workspace'),
                        )
                      else if (_embeddedLogin)
                        EmbeddedLoginForm(
                          config: config,
                          client: EmbeddedLoginClient(
                            issuer: ProfileConstants.authIssuer,
                          ),
                          onAuthorized: (callback) => context
                              .read<AuthLoginBloc>()
                              .add(CompleteOidcLoginEvent(callback)),
                        )
                      else
                        FilledButton.icon(
                          onPressed: _startingLogin ? null : _login,
                          icon: _startingLogin
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.login),
                          label: Text(
                            _startingLogin
                                ? 'Opening secure login…'
                                : 'Continue to login',
                          ),
                        ),
                    ],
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
