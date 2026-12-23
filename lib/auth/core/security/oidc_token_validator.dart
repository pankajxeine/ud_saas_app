abstract interface class OidcTokenValidator {
  Future<void> validate({
    required String idToken,
    required String issuer,
    required String clientId,
    required String nonce,
  });
}
