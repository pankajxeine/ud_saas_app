class AuthAdminEndpoints {
 const AuthAdminEndpoints({this.base='/admin/v1'}); final String base;
 String get applications=>'$base/applications';String get tenants=>'$base/tenants';String get clients=>'$base/oauth-clients';
 String clientTenants(String id)=>'$clients/$id/tenants';String get users=>'$base/users';String get memberships=>'$base/memberships';
 String get roles=>'$base/roles';String get permissions=>'$base/permissions';String get ssoConnections=>'$base/sso-connections';
 String get mfaPolicies=>'$base/mfa-policies';String get auditEvents=>'$base/audit-events';
}
