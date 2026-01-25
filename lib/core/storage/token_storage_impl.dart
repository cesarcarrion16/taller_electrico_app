import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'token_storage.dart';

/// Implementación simple y segura del token:
/// - Web: SharedPreferences
/// - Móvil: FlutterSecureStorage
class TokenStorageImpl implements TokenStorage {
  static const _tokenKey = 'auth_token';

  /// Cache en memoria para evitar lecturas repetidas de disco.
  /// (En web, el redirect del router puede llamar readToken muchas veces.)
  String? _cachedToken;
  bool _loadedOnce = false;

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  @override
  Future<void> saveToken(String token) async {
    _cachedToken = token;
    _loadedOnce = true;
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      return;
    }
    await _secure.write(key: _tokenKey, value: token);
  }

  @override
  Future<String?> readToken() async {
    // Si ya lo tenemos en memoria, devolvemos inmediato.
    if (_loadedOnce) return _cachedToken;

    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final t = prefs.getString(_tokenKey);
      _cachedToken = t;
      _loadedOnce = true;
      return t;
    }
    final t = await _secure.read(key: _tokenKey);
    _cachedToken = t;
    _loadedOnce = true;
    return t;
  }

  @override
  Future<void> deleteToken() async {
    _cachedToken = null;
    _loadedOnce = true;
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      return;
    }
    await _secure.delete(key: _tokenKey);
  }
}
