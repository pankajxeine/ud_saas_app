import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jose/jose.dart';

import 'package:ud_sass_app/core/config/app_logger.dart';

import '../security/oidc_token_validator.dart';

class OidcValidationException implements Exception {
  OidcValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class JwksOidcTokenValidator implements OidcTokenValidator {
  final log = AppLogger.getLogger('JwksOidcTokenValidator');
  JwksOidcTokenValidator({
    required this.jwksUri,
    http.Client? httpClient,
    this.cacheDuration = const Duration(minutes: 10),
    this.clockSkew = const Duration(seconds: 60),
  }) : _httpClient = httpClient ?? http.Client();

  final Uri jwksUri;
  final http.Client _httpClient;
  final Duration cacheDuration;
  final Duration clockSkew;

  JsonWebKeySet? _cachedKeySet;
  DateTime? _cacheExpiresAt;

  Future<JsonWebKeySet> _loadJwks({bool forceRefresh = false}) async {
    final now = DateTime.now().toUtc();

    if (!forceRefresh &&
        _cachedKeySet != null &&
        _cacheExpiresAt != null &&
        now.isBefore(_cacheExpiresAt!)) {
      return _cachedKeySet!;
    }

    final response = await _httpClient
        .get(jwksUri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw OidcValidationException(
        'Unable to load signing keys. HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw OidcValidationException('Invalid JWKS response.');
    }

    final keySet = JsonWebKeySet.fromJson(decoded);

    if (keySet.keys.isEmpty) {
      throw OidcValidationException('JWKS contains no signing keys.');
    }

    print('JWKS key count: ${keySet.keys.length}');

    for (final key in keySet.keys) {
      print('JWKS key metadata: ${key.toJson()}');
    }
    _cachedKeySet = keySet;
    _cacheExpiresAt = now.add(cacheDuration);

    return keySet;
  }

  @override
  Future<void> validate({
    required String idToken,
    required String issuer,
    required String clientId,
    required String nonce,
  }) async {
    try {
      print("JwksOidcTokenValidator-> validator enter");
      final parts = idToken.split('.');

      if (parts.length != 3) {
        throw OidcValidationException('Invalid JWT format.');
      }

      print('validate idTOken parts : $parts.length');
      // Read only the protected header before signature verification.

      final jws = JsonWebSignature.fromCompactSerialization(idToken);
      final header = jws.unverifiedPayload.protectedHeader?.toJson();
      print("JwksOidcTokenValidator-> header $header ");
      if (header == null) {
        throw OidcValidationException('Missing JWT header.');
      }

      final algorithm = header['alg'];
      final keyId = header['kid'];

      if (algorithm != 'RS256') {
        throw OidcValidationException(
          'Unsupported ID token algorithm: $algorithm',
        );
      }

      if (keyId is! String || keyId.isEmpty) {
        throw OidcValidationException('Missing JWT key ID.');
      }

      var keySet = await _loadJwks();

      var matchingKeys = keySet.keys.where((key) {
        final json = key.toJson();

        return json['kid'] == keyId &&
            json['kty'] == 'RSA' &&
            (json['use'] == null || json['use'] == 'sig') &&
            (json['alg'] == null || json['alg'] == 'RS256');
      }).toList();

      print("matchingKeys rotates signing key : $matchingKeys");
      // A newly rotated signing key may not exist in the cache.
      if (matchingKeys.isEmpty) {
        keySet = await _loadJwks(forceRefresh: true);

        matchingKeys = keySet.keys.where((key) {
          final json = key.toJson();

          return json['kid'] == keyId &&
              json['kty'] == 'RSA' &&
              (json['use'] == null || json['use'] == 'sig') &&
              (json['alg'] == null || json['alg'] == 'RS256');
        }).toList();
      }

      if (matchingKeys.length != 1) {
        throw OidcValidationException(
          'Unable to find a unique signing key for kid=$keyId.',
        );
      }

      final keyStore = JsonWebKeyStore()..addKey(matchingKeys.single);
      print("jwt keyStore ");
      final jwt = JsonWebToken.unverified(idToken);
      print("jwt verification start");
      final verified = await jwt.verify(keyStore);

      print("jwt verified $verified");
      if (!verified || jwt.isVerified != true) {
        throw OidcValidationException(
          'ID token signature verification failed.',
        );
      }

      // Only inspect trusted claims after successful signature verification.
      final claims = jwt.claims.toJson();

      _validateClaims(
        claims: claims,
        issuer: issuer,
        clientId: clientId,
        nonce: nonce,
      );
    } on OidcValidationException {
      rethrow;
    } on TimeoutException {
      throw OidcValidationException('JWKS request timed out.');
    } catch (error) {
      throw OidcValidationException('ID token validation failed: $error');
    }
    print("ID token validation success");
  }

  void _validateClaims({
    required Map<String, dynamic> claims,
    required String issuer,
    required String clientId,
    required String nonce,
  }) {
    print("_validateClaims Enter ");
    if (claims['iss'] != issuer) {
      throw OidcValidationException('Invalid token issuer.');
    }

    final audience = claims['aud'];

    final audiences = switch (audience) {
      String value => <String>[value],
      List values => values.whereType<String>().toList(),
      _ => <String>[],
    };

    if (!audiences.contains(clientId)) {
      throw OidcValidationException('Invalid token audience.');
    }

    final authorizedParty = claims['azp'];

    if (authorizedParty != null && authorizedParty != clientId) {
      throw OidcValidationException('Invalid authorized party.');
    }

    if (audiences.length > 1 && authorizedParty != clientId) {
      throw OidcValidationException(
        'The azp claim is required for multiple audiences.',
      );
    }

    final now = DateTime.now().toUtc();
    final nowSeconds = now.millisecondsSinceEpoch / 1000;

    final exp = _numericDate(claims['exp'], 'exp');
    final iat = _numericDate(claims['iat'], 'iat');

    if (nowSeconds - clockSkew.inSeconds >= exp) {
      throw OidcValidationException('ID token has expired.');
    }

    if (iat > nowSeconds + clockSkew.inSeconds) {
      throw OidcValidationException(
        'ID token issued-at time is in the future.',
      );
    }

    final nbfValue = claims['nbf'];

    if (nbfValue != null) {
      final nbf = _numericDate(nbfValue, 'nbf');

      if (nowSeconds + clockSkew.inSeconds < nbf) {
        throw OidcValidationException('ID token is not valid yet.');
      }
    }

    final tokenNonce = claims['nonce'];

    if (tokenNonce is! String || !_constantTimeEquals(tokenNonce, nonce)) {
      throw OidcValidationException('Invalid ID token nonce.');
    }

    print("_validateClaims sub $claims['sub'] ");
    if (claims['sub'] is! String || (claims['sub'] as String).isEmpty) {
      throw OidcValidationException('Missing ID token subject.');
    }

    print("_validateClaims end ");
  }

  double _numericDate(dynamic value, String claim) {
    if (value is num && value.isFinite) {
      return value.toDouble();
    }

    throw OidcValidationException('Missing or invalid $claim claim.');
  }

  bool _constantTimeEquals(String a, String b) {
    final left = utf8.encode(a);
    final right = utf8.encode(b);

    var difference = left.length ^ right.length;
    final length = left.length < right.length ? left.length : right.length;

    for (var i = 0; i < length; i++) {
      difference |= left[i] ^ right[i];
    }

    return difference == 0;
  }

  void dispose() {
    _httpClient.close();
  }
}
