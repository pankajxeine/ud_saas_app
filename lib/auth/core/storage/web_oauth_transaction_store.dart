import 'dart:convert';
import 'package:web/web.dart' as web;
import '../contracts/oauth_transaction_store.dart';

/// Stores only short-lived PKCE verifier/state/nonce in tab-scoped sessionStorage.
/// OAuth tokens remain in memory. The record is removed after callback processing.
class WebSessionOAuthTransactionStore implements OAuthTransactionStore {
  static const _key = 'oauth.pkce.transaction.v1';
  @override
  Future<void> save(Map<String, String> values) async {
    web.window.sessionStorage.setItem(_key, jsonEncode(values));
  }

  @override
  Future<Map<String, String>?> read() async {
    final raw = web.window.sessionStorage.getItem(_key);
    if (raw == null) return null;
    return Map<String, String>.from(jsonDecode(raw) as Map);
  }

  @override
  Future<void> clear() async {
    web.window.sessionStorage.removeItem(_key);
  }
}
