import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../../../core/utils/api_result.dart';
import '../data/auth_repository.dart';
import '../data/auth_providers.dart';
import '../../../core/providers.dart';
import '../domain/auth_session.dart';
import 'auth_session_controller.dart';

final authControllerProvider =
    AutoDisposeAsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AutoDisposeAsyncNotifier<void> {
  late final AuthRepository _repo;
  late final TokenStorage _storage;

  bool _bootstrapped = false;

  @override
  Future<void> build() async {
    _repo = ref.read(authRepositoryProvider);
    _storage = ref.read(storageProvider);
  }

  Future<ApiResult<dynamic>> login(String email, String password) async {
    state = const AsyncLoading();

    final result = await _repo.login(email: email, password: password);

    if (!(result.success && result.data != null)) {
      state = const AsyncData(null);
      return result;
    }

    // 1) Guardar token (esto sí debe completarse antes de navegar)
    await _storage.saveToken(result.data!);

    // 2) UX rápida: seteamos sesión mínima ya (al menos email) para que Drawer/
    //    UI no quede "vacía" mientras llega /profile.
    ref
        .read(authSessionProvider.notifier)
        .setSession(
          AuthSession(
            nombreCompleto: null,
            email: email,
            roles: const [],
            permissions: const [],
          ),
        );

    // 3) Traer /profile en segundo plano (NO bloquea el login)
    unawaited(() async {
      try {
        final prof = await _repo.profile();
        if (prof.success && prof.data != null) {
          final session = _parseSessionFromProfile(prof.data!);
          final normalized = _normalizeRoleIfNeeded(session);
          ref.read(authSessionProvider.notifier).setSession(normalized);
        }
      } catch (_) {
        // no-op
      }
    }());

    state = const AsyncData(null);
    return result;
  }

  /// Carga /profile para obtener roles/permisos cuando la app se abre con un
  /// token ya guardado. Es seguro llamarlo varias veces.
  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    try {
      final token = await _storage.readToken();
      if (token == null || token.isEmpty) return;

      final prof = await _repo.profile();
      if (prof.success && prof.data != null) {
        final session = _parseSessionFromProfile(prof.data!);
        ref.read(authSessionProvider.notifier).setSession(session);
      }
    } catch (_) {
      // no-op
    }
  }

  Future<void> logout() async {
    // 1) Cortamos la sesión local inmediatamente (UI rápida)
    await _storage.deleteToken();
    ref.read(authSessionProvider.notifier).clear();

    // 2) Avisamos al backend en segundo plano (si falla, no bloquea la UX)
    unawaited(
      _repo.logout().catchError((_) {
        // no-op
      }),
    );
  }

  AuthSession _parseSessionFromProfile(Map<String, dynamic> json) {
    // Soporta varias formas de ApiResponse:
    // { success, message, data: { user, roles, permissions } }
    // pero también roles dentro de user, o roles como objetos {name: ...}
    final dataAny = json['data'];
    final data = dataAny is Map<String, dynamic>
        ? dataAny
        : <String, dynamic>{};

    final userAny = data['user'];
    final user = userAny is Map<String, dynamic>
        ? userAny
        : <String, dynamic>{};

    final nombre = (user['nombre_completo'] ?? user['name'] ?? user['nombre'])
        ?.toString();
    final email = (user['email'] ?? user['correo'])?.toString();

    List<String> normalizeList(
      dynamic raw, {
      List<String> keys = const [
        'name',
        'nombre',
        'role',
        'rol',
        'permission',
        'permiso',
      ],
    }) {
      if (raw == null) return <String>[];
      if (raw is String) {
        final v = raw.trim();
        return v.isEmpty ? <String>[] : <String>[v];
      }
      if (raw is List) {
        return raw
            .map((e) {
              if (e == null) return null;
              if (e is String) return e.trim();
              if (e is Map) {
                for (final k in keys) {
                  final v = e[k];
                  if (v != null) return v.toString().trim();
                }
              }
              return e.toString().trim();
            })
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
      }
      if (raw is Map) {
        for (final k in keys) {
          final v = raw[k];
          if (v != null) {
            final s = v.toString().trim();
            return s.isEmpty ? <String>[] : <String>[s];
          }
        }
      }
      final s = raw.toString().trim();
      return s.isEmpty ? <String>[] : <String>[s];
    }

    final roles = <String>{
      ...normalizeList(
        data['roles'],
        keys: const ['name', 'nombre', 'role', 'rol'],
      ),
      ...normalizeList(
        data['role'],
        keys: const ['name', 'nombre', 'role', 'rol'],
      ),
      ...normalizeList(
        user['roles'],
        keys: const ['name', 'nombre', 'role', 'rol'],
      ),
      ...normalizeList(
        user['role'],
        keys: const ['name', 'nombre', 'role', 'rol'],
      ),
      ...normalizeList(
        user['rol'],
        keys: const ['name', 'nombre', 'role', 'rol'],
      ),
    }.toList();

    final permissions = <String>{
      ...normalizeList(
        data['permissions'],
        keys: const ['name', 'permiso', 'permission'],
      ),
      ...normalizeList(
        data['permisos'],
        keys: const ['name', 'permiso', 'permission'],
      ),
      ...normalizeList(
        user['permissions'],
        keys: const ['name', 'permiso', 'permission'],
      ),
      ...normalizeList(
        user['permisos'],
        keys: const ['name', 'permiso', 'permission'],
      ),
    }.toList();

    return AuthSession(
      nombreCompleto: nombre,
      email: email,
      roles: roles,
      permissions: permissions,
    );
  }

  /// Normaliza roles cuando el backend manda "Cliente" pero por permisos es Admin.
  /// O cuando no hay roles pero sí hay permisos que indican Admin.
  ///
  /// Nota: **No** bloquea login si no hay roles/permisos.
  AuthSession _normalizeRoleIfNeeded(AuthSession s) {
    final hasAnyRole = s.roles.isNotEmpty;
    final hasAnyPerm = s.permissions.isNotEmpty;

    final lowerRoles = s.roles.map((e) => e.toLowerCase()).toList();
    final isCliente = lowerRoles.any((r) => r.contains('cliente'));

    // Si los permisos indican admin, el getter isAdmin ya lo detecta.
    if (isCliente && s.isAdmin) {
      return s.copyWith(roles: const ['Administrador']);
    }

    // Si no hay roles pero sí admin por permisos
    if (!hasAnyRole && hasAnyPerm && s.isAdmin) {
      return s.copyWith(roles: const ['Administrador']);
    }

    return s;
  }
}
