class RoleModel {
  final int id;
  final String name;
  final String guardName;

  const RoleModel({required this.id, required this.name, required this.guardName});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? json['nombre'] ?? '').toString(),
      guardName: (json['guard_name'] ?? 'web').toString(),
    );
  }
}

class PermissionModel {
  final int id;
  final String name;
  final String guardName;

  const PermissionModel({required this.id, required this.name, required this.guardName});

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? json['nombre'] ?? '').toString(),
      guardName: (json['guard_name'] ?? 'web').toString(),
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final bool? active;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.active,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    bool? parseBool(dynamic v) {
      if (v == null) return null;
      if (v is bool) return v;
      if (v is num) return v != 0;
      final s = v.toString().toLowerCase();
      if (s == '1' || s == 'true' || s == 'activo' || s == 'active') return true;
      if (s == '0' || s == 'false' || s == 'inactivo' || s == 'inactive') return false;
      return null;
    }

    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? json['nombre'] ?? json['nombre_completo'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      active: parseBool(json['activo'] ?? json['is_active'] ?? json['active']),
    );
  }
}
