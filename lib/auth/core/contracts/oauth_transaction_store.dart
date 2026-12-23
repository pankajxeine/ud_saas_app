abstract interface class OAuthTransactionStore {
  Future<void> save(Map<String, String> values);

  Future<Map<String, String>?> read();

  Future<void> clear();
}

class MemoryOAuthTransactionStore implements OAuthTransactionStore {
  Map<String, String>? _value;

  @override
  Future<void> save(Map<String, String> values) async {
    _value = Map<String, String>.from(values);
  }

  @override
  Future<Map<String, String>?> read() async {
    final value = _value;

    return value == null ? null : Map<String, String>.from(value);
  }

  @override
  Future<void> clear() async {
    _value = null;
  }
}

/// OAuth transaction fields shared by credential, MFA and SSO flows.
class OAuthTransaction {
  const OAuthTransaction({
    required this.state,
    required this.nonce,
    required this.verifier,
    this.interactionId,
    this.tenantHint,
    this.provider,
  });

  final String state;
  final String nonce;
  final String verifier;
  final String? interactionId;
  final String? tenantHint;
  final String? provider;

  Map<String, String> toMap() {
    return {
      'state': state,
      'nonce': nonce,
      'verifier': verifier,
      if (interactionId != null) 'interaction_id': interactionId!,
      if (tenantHint != null) 'tenant_hint': tenantHint!,
      if (provider != null) 'provider': provider!,
    };
  }

  factory OAuthTransaction.fromMap(Map<String, String> map) {
    final state = map['state'];
    final nonce = map['nonce'];
    final verifier = map['verifier'];

    if (state == null || nonce == null || verifier == null) {
      throw const FormatException('Invalid OAuth transaction.');
    }

    return OAuthTransaction(
      state: state,
      nonce: nonce,
      verifier: verifier,
      interactionId: map['interaction_id'],
      tenantHint: map['tenant_hint'],
      provider: map['provider'],
    );
  }

  OAuthTransaction copyWith({
    String? interactionId,
    String? tenantHint,
    String? provider,
  }) {
    return OAuthTransaction(
      state: state,
      nonce: nonce,
      verifier: verifier,
      interactionId: interactionId ?? this.interactionId,
      tenantHint: tenantHint ?? this.tenantHint,
      provider: provider ?? this.provider,
    );
  }
}
