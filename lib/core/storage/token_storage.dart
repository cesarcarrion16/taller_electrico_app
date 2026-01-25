/// Abstracción para guardar/leer el token de sesión.
///
/// - En móvil: usa almacenamiento seguro (Keychain/Keystore).
/// - En web: usa SharedPreferences (LocalStorage).
abstract class TokenStorage {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> deleteToken();
}
