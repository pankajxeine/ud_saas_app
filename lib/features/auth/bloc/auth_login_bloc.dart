import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/auth_service.dart';
import '../../../core/config/local_storage.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/auth_user.dart';
import '../model/login_response.dart';

// Events
abstract class AuthLoginEvent {}

class CompleteOidcLoginEvent extends AuthLoginEvent {
  final Uri callbackUri;
  CompleteOidcLoginEvent(this.callbackUri);
}

// States
abstract class AuthLoginState {}

class AuthLoginInitial extends AuthLoginState {}

class AuthLoginLoading extends AuthLoginState {}

class AuthLoginSuccess extends AuthLoginState {
  final ApiOperationResponse<LoginResponse> response;

  AuthLoginSuccess(this.response);
}

class AuthLoginError extends AuthLoginState {
  final String message;

  AuthLoginError(this.message);
}

// Bloc
class AuthLoginBloc extends Bloc<AuthLoginEvent, AuthLoginState> {
  final AuthService service;

  AuthLoginBloc(this.service) : super(AuthLoginInitial()) {
    on<CompleteOidcLoginEvent>(_onCompleteOidc);
  }

  Future<void> _onCompleteOidc(CompleteOidcLoginEvent event, Emitter<AuthLoginState> emit) async {
    emit(AuthLoginLoading());
    try {
      final response = await service.completeOidcLogin(event.callbackUri);
      final storage = AppLocalStorage();
      await Future.wait([
        storage.save(StorageKeys.accessToken.name, response.accessToken),
        storage.save(StorageKeys.loggedUser.name, jsonEncode(response.user.toJson())),
        storage.save(StorageKeys.username.name, response.user.username),
        if (response.tenantId != null) storage.save(StorageKeys.tenantId.name, response.tenantId!),
        if (response.applicationId != null) storage.save(StorageKeys.selectedApplicationId.name, response.applicationId!),
      ]);
      emit(AuthLoginSuccess(ApiOperationResponse.success(response, message: 'Success')));
    } catch (error) {
      emit(AuthLoginError(error.toString().replaceFirst('Bad state: ', '')));
    }
  }

}
