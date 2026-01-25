import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_session.dart';
import 'auth_controller.dart';

/// Estado global de sesión (roles/permisos + datos básicos del usuario).
///
/// - Se llena después de login (idealmente con /profile o con la respuesta de login)
/// - Se limpia al logout
final authSessionProvider =
    NotifierProvider<AuthSessionController, AuthSession>(
  AuthSessionController.new,
);

class AuthSessionController extends Notifier<AuthSession> {
  @override
  AuthSession build() => AuthSession.empty();

  void setSession(AuthSession session) {
    state = session;
  }

  void clear() {
    state = AuthSession.empty();
  }

  /// Carga/asegura sesión (roles/permisos) usando el bootstrap del AuthController.
  /// Seguro llamarlo varias veces.
  Future<void> bootstrap() async {
    await ref.read(authControllerProvider.notifier).bootstrap();
  }
}
