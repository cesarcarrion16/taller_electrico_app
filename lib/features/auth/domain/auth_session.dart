class AuthSession {
  final String? nombreCompleto;
  final String? email;
  final List<String> roles;
  final List<String> permissions;

  const AuthSession({
    this.nombreCompleto,
    this.email,
    this.roles = const [],
    this.permissions = const [],
  });

  bool get isAdmin {
    final lowerRoles = roles.map((e) => e.toLowerCase()).toList();
    final byRole = lowerRoles.contains('admin') || lowerRoles.contains('administrador');

    // Fallback práctico: si el backend no manda roles bien pero sí manda permisos
    // típicos de administración, tratamos al usuario como admin.
    final lowerPerms = permissions.map((e) => e.toLowerCase()).toList();
    final byPerm = lowerPerms.any((p) {
      return p.contains('ver_usuarios') ||
          p.contains('crear_usuarios') ||
          p.contains('editar_usuarios') ||
          p.contains('eliminar_usuarios') ||
          p.contains('ver_roles') ||
          p.contains('ver_permisos') ||
          p.contains('admin');
    });

    return byRole || byPerm;
  }

  bool can(String permission) {
    if (isAdmin) return true;
    return permissions.contains(permission);
  }

  AuthSession copyWith({
    String? nombreCompleto,
    String? email,
    List<String>? roles,
    List<String>? permissions,
  }) {
    return AuthSession(
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      email: email ?? this.email,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
    );
  }

  static AuthSession empty() => const AuthSession();
}
