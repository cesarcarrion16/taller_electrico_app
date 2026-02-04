import 'package:flutter/foundation.dart';

/// Ajustá estos nombres según tu app.
/// La idea es: aquí guardás token, permisos y roles del usuario logueado.
class SessionManager extends ChangeNotifier {
  bool _ready = false;
  bool get ready => _ready;

  String? _token;
  String? get token => _token;

  final Set<String> _permissions = {};
  Set<String> get permissions => _permissions;

  final Set<String> _roles = {};
  Set<String> get roles => _roles;

  bool get isLoggedIn => (_token != null && _token!.isNotEmpty);

  /// Llamalo desde BootPage para inicializar (leer storage, pedir /profile, etc.)
  Future<void> init({
    String? token,
    List<String>? roleNames,
    List<String>? permissionNames,
  }) async {
    _token = token;
    _roles
      ..clear()
      ..addAll(roleNames ?? const []);
    _permissions
      ..clear()
      ..addAll(permissionNames ?? const []);

    _ready = true;
    notifyListeners();
  }

  void setToken(String? token) {
    _token = token;
    notifyListeners();
  }

  void clear() {
    _token = null;
    _roles.clear();
    _permissions.clear();
    notifyListeners();
  }
}
