/// This file is used to set the environment
enum Environment { dev, prod, test }

/// This class is used to store all environment variables
///
/// It is used in the main_local.dart file to set the environment
class ProfileConstants {
  static Map<String, dynamic>? _config;

  static void setEnvironment(Environment env) {
    switch (env) {
      case Environment.dev:
        _config = _Config.devConstants;
        break;
      case Environment.test:
        _config = _Config.testConstants;
        break;
      case Environment.prod:
        _config = _Config.prodConstants;
        break;
    }
  }

  static bool get isProduction {
    return _config == _Config.prodConstants;
  }

  static bool get isDevelopment {
    return _config == _Config.devConstants;
  }

  static bool get isTest {
    return _config == _Config.testConstants;
  }

  static dynamic get api {
    return _config![_Config.api];
  }

  /// Central auth issuer used by every application in the local environment.
  static String get authIssuer => _config![_Config.authIssuer] as String;
  static String get authClientId => _config![_Config.authClientId] as String;
  static String get authRedirectUri =>
      _config![_Config.authRedirectUri] as String;
  static String get authTenantHost =>
      _config![_Config.authTenantHost] as String;
  static String get authApiAudience =>
      _config![_Config.authApiAudience] as String;
  static bool get authEmbeddedLogin =>
      _config![_Config.authEmbeddedLogin] as bool;
}

class _Config {
  static const api = "API";
  static const authIssuer = "AUTH_ISSUER";
  static const authClientId = "AUTH_CLIENT_ID";
  static const authRedirectUri = "AUTH_REDIRECT_URI";
  static const authTenantHost = "AUTH_TENANT_HOST";
  static const authEmbeddedLogin = "AUTH_EMBEDDED_LOGIN";
  static const authApiAudience = "AUTH_API_AUDIENCE";

  static Map<String, dynamic> devConstants = {
    api: const String.fromEnvironment(
      'API_URL',
      defaultValue: 'http://localhost:3001',
    ),
    authIssuer: const String.fromEnvironment(
      'AUTH_ISSUER',
      defaultValue: 'http://localhost:9000',
    ),
    authClientId: const String.fromEnvironment(
      'AUTH_CLIENT_ID',
      defaultValue: 'demo-saas-web',
    ),
    authRedirectUri: const String.fromEnvironment(
      'AUTH_REDIRECT_URI',
      defaultValue: 'http://localhost:3000/auth/callback',
    ),
    authTenantHost: const String.fromEnvironment(
      'AUTH_TENANT_HOST',
      defaultValue: 'localhost',
    ),
    authEmbeddedLogin: const bool.fromEnvironment(
      'AUTH_EMBEDDED_LOGIN',
      defaultValue: true,
    ),
    authApiAudience: const String.fromEnvironment(
      'AUTH_API_AUDIENCE',
      defaultValue: 'http://localhost:3001',
    ),
  };

  static Map<String, dynamic> testConstants = {
    api: "mock",
    authIssuer: "http://localhost:9000",
    authClientId: "ud-saas-web",
    authRedirectUri: "http://localhost:3030/auth/callback",
    authTenantHost: "localhost",
    authEmbeddedLogin: false,
  };

  static Map<String, dynamic> prodConstants = {
    api: "https://dhw-api.onrender.com/api",
    authIssuer: "https://auth.example.com",
    authClientId: "ud-saas-web",
    authRedirectUri: "https://app.example.com/auth/callback",
    authTenantHost: "app.example.com",
    authEmbeddedLogin: false,
  };
}
