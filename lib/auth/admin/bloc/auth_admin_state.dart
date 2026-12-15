import 'package:equatable/equatable.dart';import '../data/models/admin_record.dart';
class AuthAdminState extends Equatable {
 const AuthAdminState({this.resource='applications',this.records=const[],this.loading=false,this.error,this.message});
 final String resource;final List<AdminRecord> records;final bool loading;final String? error,message;
 AuthAdminState copyWith({String? resource,List<AdminRecord>? records,bool? loading,String? error,String? message,bool clearError=false})=>
 AuthAdminState(resource:resource??this.resource,records:records??this.records,loading:loading??this.loading,error:clearError?null:(error??this.error),message:message??this.message);
 @override List<Object?> get props=>[resource,records,loading,error,message];
}
