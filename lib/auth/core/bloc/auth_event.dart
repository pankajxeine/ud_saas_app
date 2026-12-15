import 'package:equatable/equatable.dart';

import '../models/auth_session.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({this.tenantHint});
  final String? tenantHint;
  @override
  List<Object?> get props => [tenantHint];
}

final class AuthLogoutRequested extends AuthEvent {}

final class AuthRefreshRequested extends AuthEvent {}

final class AuthCallbackCompleted extends AuthEvent {}

final class AuthCredentialsLoginRequested extends AuthEvent {
  const AuthCredentialsLoginRequested({
    required this.username,
    required this.password,
    this.tenantHint,
  });
  final String username, password;
  final String? tenantHint;
  @override
  List<Object?> get props => [username, password, tenantHint];
}

final class AuthMfaRequested extends AuthEvent {
  const AuthMfaRequested(this.code);
  final String code;
  @override
  List<Object?> get props => [code];
}

final class AuthSsoRequested extends AuthEvent {
  const AuthSsoRequested(this.provider, {this.tenantHint});
  final String provider;
  final String? tenantHint;
  @override
  List<Object?> get props => [provider, tenantHint];
}

/// Received when the browser returns from the Auth Service.
///
/// Example:
/// http://localhost:3030/auth/callback?code=...&state=...
final class AuthAuthorizationCallbackReceived extends AuthEvent {
  const AuthAuthorizationCallbackReceived(this.callback);

  final Uri callback;

  @override
  List<Object?> get props => [callback];
}

class AuthSessionReceived extends AuthEvent {
  final AuthSession session;

  @override
  AuthSessionReceived(this.session);
}
