import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../contracts/token_storage.dart';
import '../models/auth_session.dart';

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'auth.session.v1';
  @override
  Future<void> save(AuthSession s) =>
      _storage.write(key: _key, value: jsonEncode(s.toJson()));
  @override
  Future<AuthSession?> read() async {
    final v = await _storage.read(key: _key);
    return v == null
        ? null
        : AuthSession.fromJson(jsonDecode(v) as Map<String, dynamic>);
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
