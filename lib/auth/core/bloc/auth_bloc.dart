import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/auth/core/models/auth_session.dart';

import '../contracts/auth_repository.dart';
import '../contracts/interactive_auth_repository.dart';
import '../data/fastify_interaction_auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState()) {
    on<AuthStarted>(_start);
    on<AuthLoginRequested>(_login);
    on<AuthLogoutRequested>(_logout);
    on<AuthRefreshRequested>(_refresh);
    on<AuthCallbackCompleted>(_callbackCompleted);
    on<AuthAuthorizationCallbackReceived>(_authorizationCallbackReceived);
    on<AuthCredentialsLoginRequested>(_credentialsLogin);
    on<AuthMfaRequested>(_mfa);
    on<AuthSsoRequested>(_sso);
    on<AuthSessionReceived>(_authSessionReceived);
  }

  final AuthRepository _repo;

  Future<void> _authSessionReceived(
    AuthSessionReceived event,
    Emitter<AuthState> emit,
  ) async {
    try {
      //final user = await _repo.loadCurrentUser();

      emit(
        AuthState(
          status: AuthStatus.authenticated,
          session: event.session,
          //user: user,
        ),
      );
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Restores a previously persisted session when the app starts.
  Future<void> _start(AuthStarted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await _repo.restoreSession();

      if (session == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          message: _friendlyError(error),
        ),
      );
    }
  }

  /// Handles username/password login without OAuth browser redirection.
  Future<void> _credentialsLogin(
    AuthCredentialsLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    final repo = _repo;

    if (repo is! InteractiveAuthRepository) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          message: 'Interactive credential login is not configured.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await repo.loginWithCredentials(
        username: event.username,
        password: event.password,
        tenantHint: event.tenantHint,
      );

      if (session == null) {
        emit(
          const AuthState(
            status: AuthStatus.failure,
            message: 'Login did not complete. Please try again.',
          ),
        );
        return;
      }

      await _emitAuthenticated(session, emit);
    } on MfaRequiredException catch (error) {
      emit(
        AuthState(status: AuthStatus.mfaRequired, mfaMessage: error.message),
      );
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Completes MFA verification and establishes the authenticated session.
  Future<void> _mfa(AuthMfaRequested event, Emitter<AuthState> emit) async {
    final repo = _repo;

    if (repo is! InteractiveAuthRepository) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          message: 'MFA authentication is not configured.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await repo.verifyMfa(code: event.code);

      await _emitAuthenticated(session, emit);
    } on MfaRequiredException catch (error) {
      emit(
        AuthState(status: AuthStatus.mfaRequired, mfaMessage: error.message),
      );
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Starts external SSO, such as Google or Microsoft.
  ///
  /// The repository must complete the browser callback and persist the
  /// session before returning the AuthSession.
  Future<void> _sso(AuthSsoRequested event, Emitter<AuthState> emit) async {
    final repo = _repo;

    if (repo is! InteractiveAuthRepository) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          message: 'SSO authentication is not configured.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await repo.startSso(
        provider: event.provider,
        tenantHint: event.tenantHint,
      );

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Handles the actual OAuth callback returned by Fastify Auth Service.
  ///
  /// This is the important handler for your current issue.
  Future<void> _authorizationCallbackReceived(
    AuthAuthorizationCallbackReceived event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await _repo.completeAuthorization(event.callback);

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Use only if the callback was already processed and tokens persisted.
  Future<void> _callbackCompleted(
    AuthCallbackCompleted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await _repo.restoreSession();

      if (session == null) {
        throw StateError(
          'Callback completed, but no authenticated session was found.',
        );
      }

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Regular OAuth login, if supported by your repository.
  Future<void> _login(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      final session = await _repo.login(tenantHint: event.tenantHint);

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  Future<void> _refresh(
    AuthRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final session = await _repo.refreshSession();

      await _emitAuthenticated(session, emit);
    } catch (error) {
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          message: _friendlyError(error),
        ),
      );
    }
  }

  Future<void> _logout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    try {
      await _repo.logout();

      emit(const AuthState(status: AuthStatus.unauthenticated));
    } catch (error) {
      emit(
        AuthState(status: AuthStatus.failure, message: _friendlyError(error)),
      );
    }
  }

  /// Centralized authenticated-state creation.
  Future<void> _emitAuthenticated(
    AuthSession session,
    Emitter<AuthState> emit,
  ) async {
    //final user = await _repo.loadCurrentUser();

    emit(
      AuthState(
        status: AuthStatus.authenticated,
        session: session,
      ), //user: user),
    );
  }

  String _friendlyError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['error_description'] != null) {
        return data['error_description'].toString();
      }

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }

      switch (error.response?.statusCode) {
        case 400:
          return 'The authentication request is invalid. Please try again.';
        case 401:
          return 'Your session is invalid or has expired.';
        case 403:
          return 'You are not authorized to access this application.';
        case 429:
          return 'Too many attempts. Please wait and try again.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  // Future<void> restoreAuthentication(Emitter<AuthState> emit) async {
  //   emit(AuthState.loading);

  //   try {
  //     final session = await _repo.restoreSession();

  //     if (session == null) {
  //       emit(AuthState.unauthenticated);
  //       return;
  //     }

  //     final user = await _repo.loadCurrentUser();

  //     emit(AuthState.authenticated(session: session, user: user));
  //   } catch (e) {
  //     emit(AuthState.unauthenticated);
  //   }
  // }
}
