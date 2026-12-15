import 'package:equatable/equatable.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    this.idToken,
    this.tokenType = 'Bearer',
    this.expiresAt,
    this.scope,
  });

  final String accessToken;
  final String? refreshToken;
  final String? idToken;
  final String? scope;
  final String tokenType;
  final DateTime? expiresAt;

  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return true;

    return !DateTime.now().toUtc().isBefore(expiry.toUtc());
  }

  bool isExpiringSoon({Duration window = const Duration(seconds: 60)}) {
    final expiry = expiresAt;
    if (expiry == null) return true;

    return !DateTime.now().toUtc().add(window).isBefore(expiry.toUtc());
  }

  factory AuthSession.fromTokenResponse(
    Map<String, dynamic> json, {
    AuthSession? previousSession,
  }) {
    final accessToken = json['access_token']?.toString();

    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('Missing access_token.');
    }

    final rawExpiresIn = json['expires_in'];
    final expiresIn = rawExpiresIn is num
        ? rawExpiresIn.toInt()
        : int.tryParse(rawExpiresIn?.toString() ?? '');

    DateTime? expiresAt;

    if (expiresIn != null && expiresIn > 0) {
      expiresAt = DateTime.now().toUtc().add(Duration(seconds: expiresIn));
    }

    return AuthSession(
      accessToken: accessToken,
      refreshToken:
          json['refresh_token']?.toString() ?? previousSession?.refreshToken,
      idToken: json['id_token']?.toString() ?? previousSession?.idToken,
      tokenType: json['token_type']?.toString() ?? 'Bearer',
      expiresAt: expiresAt,
      scope: json['scope']?.toString() ?? previousSession?.scope,
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'id_token': idToken,
    'token_type': tokenType,
    'expires_at': expiresAt?.toUtc().toIso8601String(),
    'scope': scope,
  };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      idToken: json['id_token'] as String?,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String).toUtc(),
      scope: json['scope'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    idToken,
    tokenType,
    expiresAt,
    scope,
  ];
}
