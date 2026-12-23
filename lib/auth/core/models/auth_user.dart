import 'package:equatable/equatable.dart';
class AuthUser extends Equatable {
 const AuthUser({required this.id,this.email,this.name,this.applicationId,this.tenantId,this.membershipId,this.roles=const [],this.permissions=const []});
 final String id; final String? email,name,applicationId,tenantId,membershipId; final List<String> roles,permissions;
 @override List<Object?> get props=>[id,email,name,applicationId,tenantId,membershipId,roles,permissions];
}
