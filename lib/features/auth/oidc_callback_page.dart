import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'bloc/auth_login_bloc.dart';

/// Completes the local auth_service Authorization Code + PKCE callback.
class OidcCallbackPage extends StatefulWidget {
  const OidcCallbackPage({required this.callbackUri, super.key});
  final Uri callbackUri;

  @override
  State<OidcCallbackPage> createState() => _OidcCallbackPageState();
}

class _OidcCallbackPageState extends State<OidcCallbackPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthLoginBloc>().add(CompleteOidcLoginEvent(widget.callbackUri));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthLoginBloc, AuthLoginState>(
      listener: (context, state) {
        if (state is AuthLoginSuccess) context.go('/dashboard');
      },
      child: Scaffold(
        body: Center(
          child: BlocBuilder<AuthLoginBloc, AuthLoginState>(
            builder: (context, state) => state is AuthLoginError
                ? Text(state.message)
                : const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}
