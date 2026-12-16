import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jose/jose.dart';

class AccessTokenValidator {
  AccessTokenValidator({
    required this.jwksUri,
    required this.issuer,
    required this.expectedAudience,
    http.Client? httpClient,
    this.clockSkew = const Duration(seconds: 60),
  }) : _httpClient = httpClient ?? http.Client();

  final Uri jwksUri;
  final String issuer;
  final String expectedAudience;
  final http.Client _httpClient;
  final Duration clockSkew;

  JsonWebKeySet? _keySet;
  DateTime? _cacheExpiry;

  Future<JsonWebKeySet>? _loadingKeys;

  Future<JsonWebKeySet> _loadKeys({bool forceRefresh = false}) async {
    final now = DateTime.now().toUtc();

    if (!forceRefresh &&
        _keySet != null &&
        _cacheExpiry != null &&
        now.isBefore(_cacheExpiry!)) {
      return _keySet!;
    }

    if (_loadingKeys != null) {
      return _loadingKeys!;
    }

    final future = _fetchKeys();
    _loadingKeys = future;

    try {
      return await future;
    } finally {
      _loadingKeys = null;
    }
  }

  Future<JsonWebKeySet> _fetchKeys() async {
    final response = await _httpClient
        .get(jwksUri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Unable to load JWKS: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid JWKS response');
    }

    final keys = JsonWebKeySet.fromJson(decoded);

    if (keys.keys.isEmpty) {
      throw Exception('No signing keys found');
    }

    _keySet = keys;
    _cacheExpiry = DateTime.now().toUtc().add(const Duration(minutes: 10));

    return keys;
  }

  Future<Map<String, dynamic>> validate(String accessToken) async {
    try {
      final parts = accessToken.split('.');

      if (parts.length != 3) {
        throw Exception('Access token is not a JWT');
      }

      final jws = JsonWebSignature.fromCompactSerialization(accessToken);

      final header = jws.unverifiedPayload.protectedHeader?.toJson();

      if (header == null ||
          header['alg'] != 'RS256' ||
          header['kid'] is! String ||
          (header['typ'] != null && header['typ'] != 'at+jwt')) {
        throw Exception('Invalid access token header');
      }

      final kid = header['kid'] as String;

      var keys = await _loadKeys();

      List<JsonWebKey> matchingKeys = keys.keys.where((key) {
        final json = key.toJson();

        return json['kid'] == kid &&
            json['kty'] == 'RSA' &&
            (json['use'] == null || json['use'] == 'sig') &&
            (json['alg'] == null || json['alg'] == 'RS256');
      }).toList();

      if (matchingKeys.isEmpty) {
        keys = await _loadKeys(forceRefresh: true);

        matchingKeys = keys.keys.where((key) {
          final json = key.toJson();

          return json['kid'] == kid &&
              json['kty'] == 'RSA' &&
              (json['use'] == null || json['use'] == 'sig') &&
              (json['alg'] == null || json['alg'] == 'RS256');
        }).toList();
      }

      if (matchingKeys.length != 1) {
        throw Exception('Signing key not found');
      }

      final keyStore = JsonWebKeyStore()..addKey(matchingKeys.single);

      final jwt = JsonWebToken.unverified(accessToken);

      final verified = await jwt.verify(keyStore);

      if (!verified || jwt.isVerified != true) {
        throw Exception('Invalid access token signature');
      }

      final claims = jwt.claims.toJson();

      _validateClaims(claims);

      return claims;
    } on TimeoutException {
      throw Exception('JWKS request timed out');
    }
  }

  void _validateClaims(Map<String, dynamic> claims) {
    if (claims['iss'] != issuer) {
      throw Exception('Invalid access token issuer');
    }

    final audience = claims['aud'];

    final audiences = audience is String
        ? [audience]
        : audience is List && audience.every((item) => item is String)
        ? audience.cast<String>()
        : <String>[];

    if (!audiences.contains(expectedAudience)) {
      throw Exception('Invalid access token audience');
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch / 1000;

    final exp = claims['exp'];
    final iat = claims['iat'];

    if (exp is! num || !exp.isFinite || iat is! num || !iat.isFinite) {
      throw Exception('Missing or invalid access token timestamps');
    }

    if (now - clockSkew.inSeconds >= exp) {
      throw Exception('Access token expired');
    }

    if (iat > now + clockSkew.inSeconds) {
      throw Exception('Invalid access token issued-at time');
    }

    final scope = claims['scope'];

    if (scope is! String || scope.isEmpty) {
      throw Exception('Missing access token scopes');
    }

    if (claims['sub'] is! String || (claims['sub'] as String).isEmpty) {
      throw Exception('Missing access token subject');
    }

    final nbf = claims['nbf'];

    if (nbf != null) {
      if (nbf is! num || !nbf.isFinite) {
        throw Exception('Invalid access token not-before time');
      }

      if (nbf > now + clockSkew.inSeconds) {
        throw Exception('Access token is not yet valid');
      }
    }
  }

  Set<String> getScopes(Map<String, dynamic> claims) {
    final scope = claims['scope'];

    if (scope is! String || scope.trim().isEmpty) {
      throw Exception('Missing access token scopes');
    }

    return scope
        .split(RegExp(r'\s+'))
        .where((value) => value.isNotEmpty)
        .toSet();
  }

  void dispose() {
    _httpClient.close();
  }
}
