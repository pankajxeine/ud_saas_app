import 'package:equatable/equatable.dart';
sealed class AuthAdminEvent extends Equatable {const AuthAdminEvent();@override List<Object?> get props=>[];}
final class AdminSelectResource extends AuthAdminEvent {const AdminSelectResource(this.resource);final String resource;@override List<Object?> get props=>[resource];}
final class AdminReload extends AuthAdminEvent {}
final class AdminCreate extends AuthAdminEvent {const AdminCreate(this.resource,this.payload);final String resource;final Map<String,dynamic> payload;@override List<Object?> get props=>[resource,payload];}
final class AdminUpdate extends AuthAdminEvent {const AdminUpdate(this.resource,this.id,this.payload);final String resource,id;final Map<String,dynamic> payload;@override List<Object?> get props=>[resource,id,payload];}
final class AdminDelete extends AuthAdminEvent {const AdminDelete(this.resource,this.id);final String resource,id;@override List<Object?> get props=>[resource,id];}
