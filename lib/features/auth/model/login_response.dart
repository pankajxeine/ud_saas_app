import 'auth_user.dart';

class LoginResponse {
  final String accessToken;
  final String? refreshToken;
  final AuthUser user;
  final String? expiresIn;
  final String? tenantId;
  final String? applicationId;

  LoginResponse({
    required this.accessToken,
    this.refreshToken,
    required this.user,
    this.expiresIn,
    this.tenantId,
    this.applicationId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    accessToken: (json['accessToken'] ?? json['access_token']) as String,
    user: AuthUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    expiresIn: json['expiresIn']?.toString() ?? json['expires_in']?.toString(),
    tenantId: (json['tenantId'] ?? json['tenant_id'])?.toString(),
    applicationId: (json['applicationId'] ?? json['application_id'])?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'user': user.toJson(),
    'expiresIn': expiresIn,
    'tenantId': tenantId,
    'applicationId': applicationId,
  };
}
