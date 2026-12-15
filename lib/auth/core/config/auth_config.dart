class AuthConfig {
  const AuthConfig({
    required this.issuer,
    required this.clientId,
    required this.redirectUri,
    required this.apiAudience,
    this.authorizationPath = '/oauth/auth',
    this.tokenPath = '/oauth/token',
    this.logoutPath = '/oauth/logout',
    this.userInfoPath = '/oauth/me',
    this.interactionPath = '/auth/interactions',
    this.scopes = const ['openid', 'profile', 'email', 'offline_access'],
  });

  final String issuer;
  final String clientId;
  final String redirectUri;
  final String apiAudience;

  final String authorizationPath;
  final String tokenPath;
  final String logoutPath;
  final String userInfoPath;
  final String interactionPath;

  final List<String> scopes;

  Uri endpoint(String path) => Uri.parse(issuer).resolve(path);
}
