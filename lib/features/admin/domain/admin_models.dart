class AdminUser {
  final int id;
  final String? nombre;
  final String? email;
  final String? usuario;
  final bool? activo;

  AdminUser({
    required this.id,
    this.nombre,
    this.email,
    this.usuario,
    this.activo,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['id'] ?? 0) as int,
      nombre: (json['nombre'] ?? json['name'] ?? json['nombre_completo'])?.toString(),
      email: (json['email'])?.toString(),
      usuario: (json['usuario'] ?? json['username'])?.toString(),
      activo: json['activo'] is bool ? json['activo'] as bool : null,
    );
  }
}

class AdminRole {
  final int id;
  final String nombre;
  final String? descripcion;

  AdminRole({required this.id, required this.nombre, this.descripcion});

  factory AdminRole.fromJson(Map<String, dynamic> json) {
    return AdminRole(
      id: (json['id'] ?? 0) as int,
      nombre: (json['nombre'] ?? json['name'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? json['description'])?.toString(),
    );
  }
}

class AdminPermission {
  final int id;
  final String nombre;
  final String? descripcion;

  AdminPermission({required this.id, required this.nombre, this.descripcion});

  factory AdminPermission.fromJson(Map<String, dynamic> json) {
    return AdminPermission(
      id: (json['id'] ?? 0) as int,
      nombre: (json['nombre'] ?? json['name'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? json['description'])?.toString(),
    );
  }
}
