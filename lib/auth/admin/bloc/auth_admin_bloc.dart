import 'package:flutter_bloc/flutter_bloc.dart';import '../data/auth_admin_api.dart';import 'auth_admin_event.dart';import 'auth_admin_state.dart';
class AuthAdminBloc extends Bloc<AuthAdminEvent,AuthAdminState> {
 AuthAdminBloc(this._api):super(const AuthAdminState()){on<AdminSelectResource>((e,emit)async{emit(state.copyWith(resource:e.resource,loading:true,clearError:true));await _load(e.resource,emit);});
 on<AdminReload>((e,emit)async{emit(state.copyWith(loading:true,clearError:true));await _load(state.resource,emit);});
 on<AdminCreate>((e,emit)async{emit(state.copyWith(loading:true));try{await _api.create(e.resource,e.payload);await _load(e.resource,emit,'Created');}catch(x){emit(state.copyWith(loading:false,error:'$x'));}});
 on<AdminUpdate>((e,emit)async{emit(state.copyWith(loading:true));try{await _api.update(e.resource,e.id,e.payload);await _load(e.resource,emit,'Updated');}catch(x){emit(state.copyWith(loading:false,error:'$x'));}});
 on<AdminDelete>((e,emit)async{emit(state.copyWith(loading:true));try{await _api.delete(e.resource,e.id);await _load(e.resource,emit,'Deleted');}catch(x){emit(state.copyWith(loading:false,error:'$x'));}});}
 final AuthAdminApi _api;
 Future<void> _load(String r,Emitter<AuthAdminState> emit,[String? message])async{try{emit(state.copyWith(resource:r,records:await _api.list(r),loading:false,message:message));}catch(x){emit(state.copyWith(loading:false,error:'$x'));}}
}
