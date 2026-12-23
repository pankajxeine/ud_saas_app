import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/bloc/auth_bloc.dart';
import '../../core/bloc/auth_event.dart';
import '../../core/bloc/auth_state.dart';
import '../../core/contracts/interactive_auth_repository.dart';
import '../../core/contracts/oauth_transaction_store.dart';

class AuthCallbackPage extends StatefulWidget {
  const AuthCallbackPage({
    super.key,
    required this.repository,
    required this.transactionStore,
  });

  final InteractiveAuthRepository repository;
  final OAuthTransactionStore transactionStore;

  @override
  State<AuthCallbackPage> createState() => _AuthCallbackPageState();
}

class _AuthCallbackPageState extends State<AuthCallbackPage> {
  String? _returnTo;
  String? _error;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _completeLogin();
    });
  }

  Future<void> _completeLogin() async {
    if (_started) return;
    _started = true;

    try {
      // Read before completeAuthorization clears the transaction.
      final transaction = await widget.transactionStore.read();

      _returnTo = _safeReturnTo(transaction?['return_to']);

      final session = await widget.repository.completeAuthorization(Uri.base);

      if (!mounted) return;

      // This event now emits AuthStatus.authenticated.
      context.read<AuthBloc>().add(AuthSessionReceived(session));
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
      });
    }
  }

  String? _safeReturnTo(String? value) {
    if (value == null || value.isEmpty) return null;

    final uri = Uri.tryParse(value);

    if (uri == null ||
        !value.startsWith('/') ||
        value.startsWith('//') ||
        uri.hasAuthority ||
        uri.hasScheme ||
        uri.path == '/login' ||
        uri.path == '/auth/callback') {
      return null;
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go(_returnTo ?? '/dashboard');
        }

        if (state.status == AuthStatus.failure) {
          setState(() {
            _error = state.message ?? 'Authentication failed.';
          });
        }
      },
      child: Scaffold(
        body: Center(
          child: _error == null
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Completing sign in...'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    Text(_error!),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Back to login'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
