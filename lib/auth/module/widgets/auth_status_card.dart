import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/bloc/auth_bloc.dart';
import '../../core/bloc/auth_event.dart';
import '../../core/bloc/auth_state.dart';

class AuthStatusCard extends StatelessWidget {
  const AuthStatusCard({super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: BlocBuilder<AuthBloc, AuthState>(
      builder: (context, s) => ListTile(
        leading: const Icon(Icons.account_circle),
        title: Text(s.user?.name ?? s.user?.email ?? s.status.name),
        subtitle: Text(s.user?.tenantId ?? 'No active tenant'),
        trailing: IconButton(
          onPressed: s.status == AuthStatus.authenticated
              ? () => context.read<AuthBloc>().add(AuthLogoutRequested())
              : null,
          icon: const Icon(Icons.logout),
        ),
      ),
    ),
  );
}
