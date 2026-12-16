class AuthConfig {
  const AuthConfig({
    required this.issuer,
    required this.clientId,
    required this.redirectUri,
    required this.apiAudience,
    this.jwksPath = '/jwks',
    this.authorizationPath = '/oauth/auth',
    this.tokenPath = '/oauth/token',
    this.logoutPath = '/oauth/logout',
    this.userInfoPath = '/oauth/me',
    this.interactionPath = '/auth/interactions',
    this.clockSkew = const Duration(seconds: 60),
    this.scopes = const [
      'openid',
      'profile',
      'email',
      'offline_access',
      'api:access',
    ],
  });

  final String issuer;
  final String clientId;
  final String redirectUri;

  /// Expected audience of the Resource API access token.
  final String apiAudience;

  final String jwksPath;
  final String authorizationPath;
  final String tokenPath;
  final String logoutPath;
  final String userInfoPath;
  final String interactionPath;

  final Duration clockSkew;
  final List<String> scopes;

  Uri endpoint(String path) {
    return Uri.parse(issuer).resolve(path);
  }

  Uri get jwksUri => endpoint(jwksPath);

  Uri get issuerUri => Uri.parse(issuer);
}
