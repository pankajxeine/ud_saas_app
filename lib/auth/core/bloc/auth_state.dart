import 'package:equatable/equatable.dart';
import '../models/auth_session.dart';
import '../models/auth_user.dart';

enum AuthStatus {
  initial,
  loading,
  unauthenticated,
  authenticated,
  mfaRequired,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.session,
    this.user,
    this.message,
    this.mfaMessage,
  });
  final AuthStatus status;
  final AuthSession? session;
  final AuthUser? user;
  final String? message;
  final String? mfaMessage;
  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    AuthUser? user,
    String? message,
    bool clearMessage = false,
    String? mfaMessage,
  }) => AuthState(
    status: status ?? this.status,
    session: session ?? this.session,
    user: user ?? this.user,
    message: clearMessage ? null : (message ?? this.message),
    mfaMessage: mfaMessage ?? this.mfaMessage,
  );
  @override
  List<Object?> get props => [status, session, user, message, mfaMessage];
}
