import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class PkcePair {
  const PkcePair({required this.verifier, required this.challenge});

  final String verifier;
  final String challenge;
}

class PkceService {
  PkceService({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  /// Generates a cryptographically random URL-safe string.
  ///
  /// 64 random bytes produce an 86-character Base64URL verifier,
  /// within the RFC 7636 requirement of 43–128 characters.
  String randomUrlSafe([int byteLength = 64]) {
    if (byteLength <= 0) {
      throw ArgumentError.value(
        byteLength,
        'byteLength',
        'Must be greater than zero.',
      );
    }

    final bytes = List<int>.generate(
      byteLength,
      (_) => _random.nextInt(256),
      growable: false,
    );

    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Creates a PKCE verifier and its S256 challenge.
  PkcePair createPair() {
    final verifier = randomUrlSafe(64);

    final digest = sha256.convert(ascii.encode(verifier));

    final challenge = base64UrlEncode(digest.bytes).replaceAll('=', '');

    return PkcePair(verifier: verifier, challenge: challenge);
  }
}
