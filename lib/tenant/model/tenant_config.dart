/// Tenant/application configuration returned by the central auth service.
class TenantConfig {
  const TenantConfig({
    required this.applicationId,
    required this.tenantId,
    required this.tenantName,
    required this.clientId,
    required this.redirectUri,
  });

  final String applicationId;
  final String tenantId;
  final String tenantName;
  final String clientId;
  final String redirectUri;

  factory TenantConfig.fromJson(Map<String, dynamic> json) => TenantConfig(
    applicationId: (json['application_id'] ?? json['applicationId']).toString(),
    tenantId: (json['tenant_id'] ?? json['tenantId']).toString(),
    tenantName: (json['tenant_name'] ?? json['tenantName']).toString(),
    clientId: (json['client_id'] ?? json['clientId']).toString(),
    redirectUri: (json['redirectUri'] ?? json['redirect_uri']).toString(),
  );

  Map<String, dynamic> toJson() => {
    'application_id': applicationId,
    'tenant_id': tenantId,
    'tenant_name': tenantName,
    'client_id': clientId,
    'redirectUri': redirectUri,
  };
}
