import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/auth_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/config/local_storage.dart';
import '../../../core/models/api_operation_response.dart';
import '../../../core/utils/security_utils.dart';
import 'dart:convert';
import '../model/auth_user.dart';
import '../model/login_request.dart';
import '../model/login_response.dart';
import '../model/register_request.dart';

// Events
abstract class AuthRefreshEvent {}

class LoadAuthRefreshEvent extends AuthRefreshEvent {


  LoadAuthRefreshEvent();
}

// States
abstract class AuthRefreshState {}

class AuthRefreshInitial extends AuthRefreshState {}

class AuthRefreshLoading extends AuthRefreshState {}

class AuthRefreshSuccess<T> extends AuthRefreshState {
  final ApiOperationResponse<T> response;

  AuthRefreshSuccess(this.response);
}

class AuthRefreshError extends AuthRefreshState {
  final String message;

  AuthRefreshError(this.message);
}

// Bloc
class AuthRefreshBloc extends Bloc<AuthRefreshEvent, AuthRefreshState> {
  final AuthService service;
  final log = AppLogger.getLogger('AuthRefreshBloc');

  AuthRefreshBloc(this.service) : super(AuthRefreshInitial()) {
    on<LoadAuthRefreshEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadAuthRefreshEvent event,
    Emitter<AuthRefreshState> emit,
  ) async {
    log.info('Bloc handling AuthRefreshEvent');
    emit(AuthRefreshLoading());

    try {
      final response = await service.authRefresh();

      if (response.status) {
        final loginResponse = response.body;
        if (loginResponse != null) {
          final storage = AppLocalStorage();
          await Future.wait([
            storage.save(StorageKeys.accessToken.name, loginResponse.accessToken),
            storage.save(
              StorageKeys.loggedUser.name,
              jsonEncode(loginResponse.user.toJson()),
            ),
            storage.save(StorageKeys.username.name, loginResponse.user.username),
            if (loginResponse.tenantId != null)
              storage.save(StorageKeys.tenantId.name, loginResponse.tenantId!),
            if (loginResponse.applicationId != null)
              storage.save(StorageKeys.selectedApplicationId.name, loginResponse.applicationId!),
          ]);
        }
        emit(AuthRefreshSuccess(response));
      } else {
        await SecurityUtils.clearAuthSession();
        emit(AuthRefreshError(response.message));
      }
    } catch (e, stack) {
      log.error('AuthRefresh failed: $e\n$stack');
      await SecurityUtils.clearAuthSession();
      emit(AuthRefreshError('Exception occurred: $e'));
    }
  }
}
