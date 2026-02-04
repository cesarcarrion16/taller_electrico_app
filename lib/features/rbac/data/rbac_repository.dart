import 'package:dio/dio.dart';

import '../../../core/utils/api_result.dart';
import '../domain/rbac_models.dart';

/// Repositorio RBAC (Spatie) - endpoints del backend.
///
/// Convención esperada del backend (todas válidas en tu API):
/// - CRUD: /api/roles, /api/usuarios
/// - Listado: /api/permisos
/// - Asignación: /api/roles/{id}/permisos , /api/roles/{id}/permisos/sync
/// - Asignación: /api/usuarios/{id}/roles , /api/usuarios/{id}/roles/sync
class RbacRepository {
  final Dio _dio;

  RbacRepository(this._dio);

  /// Helper: extrae la lista "data" estándar o acepta lista directa.
  List<dynamic> _extractList(dynamic json) {
    if (json is List) return json;
    if (json is Map<String, dynamic>) {
      final d = json['data'];
      if (d is List) return d;
      // Algunos endpoints devuelven {data: {items: []}}
      if (d is Map && d['items'] is List) return (d['items'] as List);
    }
    return const [];
  }

  /// Helper: extrae un objeto "data" (map) o devuelve el map directo.
  Map<String, dynamic>? _extractMap(dynamic json) {
    if (json is Map<String, dynamic>) {
      final d = json['data'];
      if (d is Map<String, dynamic>) return d;
      return json;
    }
    return null;
  }

  /// Resultado paginado tolerante a distintos formatos de backend.
  /// - Backend simple: {data: []}
  /// - Backend paginado: {data: {items: [], total: 123, page: 1, per_page: 20}}
  /// - Laravel paginator: {data: [...], meta: {current_page, per_page, total}}
  ({List<dynamic> items, int page, int perPage, int? total}) _extractPaged(
    dynamic json, {
    required int fallbackPage,
    required int fallbackPerPage,
  }) {
    // Laravel paginator style
    if (json is Map<String, dynamic>) {
      final data = json['data'];
      final meta = json['meta'];
      if (data is List && meta is Map) {
        final page = (meta['current_page'] as num?)?.toInt() ?? fallbackPage;
        final perPage = (meta['per_page'] as num?)?.toInt() ?? fallbackPerPage;
        final total = (meta['total'] as num?)?.toInt();
        return (items: data, page: page, perPage: perPage, total: total);
      }

      // Our style {data: {items: [], total: ...}}
      if (data is Map) {
        final items = (data['items'] is List) ? (data['items'] as List) : const <dynamic>[];
        final page = (data['page'] as num?)?.toInt() ?? fallbackPage;
        final perPage = (data['per_page'] as num?)?.toInt() ?? (data['perPage'] as num?)?.toInt() ?? fallbackPerPage;
        final total = (data['total'] as num?)?.toInt();
        if (items.isNotEmpty) {
          return (items: items, page: page, perPage: perPage, total: total);
        }
      }
    }

    // Fallback: list
    final list = _extractList(json);
    return (items: list, page: fallbackPage, perPage: fallbackPerPage, total: list.length);
  }

  Future<ApiResult<List<RoleModel>>> listRoles() async {
    try {
      final res = await _dio.get('/api/roles');
      final list = _extractList(res.data);
      final roles = list
          .whereType<Map>()
          .map((e) => RoleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return ApiResult(success: true, data: roles);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<RoleModel>> createRole({required String name}) async {
    try {
      final res = await _dio.post('/api/roles', data: {'name': name});
      final json = res.data;
      if (json is Map<String, dynamic>) {
        final d = json['data'];
        if (d is Map) {
          return ApiResult(success: true, message: json['message']?.toString(), data: RoleModel.fromJson(Map<String, dynamic>.from(d)));
        }
      }
      return ApiResult(success: true, message: 'Rol creado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<RoleModel>> updateRole({required int id, required String name}) async {
    try {
      final res = await _dio.put('/api/roles/$id', data: {'name': name});
      final json = res.data;
      if (json is Map<String, dynamic>) {
        final d = json['data'];
        if (d is Map) {
          return ApiResult(success: true, message: json['message']?.toString(), data: RoleModel.fromJson(Map<String, dynamic>.from(d)));
        }
      }
      return ApiResult(success: true, message: 'Rol actualizado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<void>> deleteRole(int id) async {
    try {
      final res = await _dio.delete('/api/roles/$id');
      final json = res.data;
      if (json is Map<String, dynamic>) {
        return ApiResult(success: json['success'] == true, message: json['message']?.toString());
      }
      return ApiResult(success: true, message: 'Rol eliminado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<List<PermissionModel>>> listPermissions() async {
    try {
      final res = await _dio.get('/api/permisos');
      final list = _extractList(res.data);
      final perms = list
          .whereType<Map>()
          .map((e) => PermissionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return ApiResult(success: true, data: perms);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<List<PermissionModel>>> getRolePermissions(int roleId) async {
    try {
      final res = await _dio.get('/api/roles/$roleId/permisos');
      final list = _extractList(res.data);
      final perms = list
          .whereType<Map>()
          .map((e) => PermissionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return ApiResult(success: true, data: perms);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<void>> syncRolePermissions({required int roleId, required List<dynamic> permissions}) async {
    try {
      // Preferimos el endpoint /sync (ya lo tenés) y si no existe, caemos al PUT clásico.
      try {
        final res = await _dio.post('/api/roles/$roleId/permisos/sync', data: {'permissions': permissions});
        final json = res.data;
        if (json is Map<String, dynamic>) {
          return ApiResult(success: json['success'] == true, message: json['message']?.toString());
        }
        return ApiResult(success: true, message: 'Permisos sincronizados');
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          final res = await _dio.put('/api/roles/$roleId/permisos', data: {'permission_ids': permissions});
          final json = res.data;
          if (json is Map<String, dynamic>) {
            return ApiResult(success: json['success'] == true, message: json['message']?.toString());
          }
          return ApiResult(success: true, message: 'Permisos sincronizados');
        }
        rethrow;
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  /// Lista de usuarios con soporte de búsqueda/paginación.
  ///
  /// - Si tu backend NO pagina, este método igual funciona y pagina del lado Flutter.
  /// - Si tu backend SÍ pagina (meta o data.items), lo usa.
  Future<ApiResult<({List<UserModel> items, int page, int perPage, int? total})>> listUsersPaged({
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final res = await _dio.get(
        '/api/usuarios',
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
          // Variantes comunes
          'page': page,
          'per_page': perPage,
          'perPage': perPage,
        },
      );

      final extracted = _extractPaged(res.data, fallbackPage: page, fallbackPerPage: perPage);
      final raw = extracted.items;
      final all = raw
          .whereType<Map>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // Si el backend devolvió lista completa (fallback), aplicamos filtro y paginamos local.
      if (extracted.total == all.length && (res.data is List || (res.data is Map && (res.data as Map)['meta'] == null && ((res.data as Map)['data'] is List)))) {
        final q = (query ?? '').trim().toLowerCase();
        final filtered = q.isEmpty
            ? all
            : all.where((u) => u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q)).toList();

        final start = (page - 1) * perPage;
        final end = (start + perPage).clamp(0, filtered.length);
        final slice = start >= filtered.length ? <UserModel>[] : filtered.sublist(start, end);
        return ApiResult(success: true, data: (items: slice, page: page, perPage: perPage, total: filtered.length));
      }

      return ApiResult(success: true, data: (items: all, page: extracted.page, perPage: extracted.perPage, total: extracted.total));
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  /// Usuarios que tienen un rol (si el backend expone /api/roles/{id}/usuarios).
  Future<ApiResult<({List<UserModel> items, int page, int perPage, int? total})>> listUsersByRole({
    required int roleId,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final res = await _dio.get(
        '/api/roles/$roleId/usuarios',
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
          'page': page,
          'per_page': perPage,
          'perPage': perPage,
        },
      );

      final extracted = _extractPaged(res.data, fallbackPage: page, fallbackPerPage: perPage);
      final raw = extracted.items;
      final all = raw
          .whereType<Map>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // Igual que arriba: si no hay paginación real, hacemos paginado local.
      if (extracted.total == all.length && (res.data is List || (res.data is Map && (res.data as Map)['meta'] == null && ((res.data as Map)['data'] is List)))) {
        final q = (query ?? '').trim().toLowerCase();
        final filtered = q.isEmpty
            ? all
            : all.where((u) => u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q)).toList();

        final start = (page - 1) * perPage;
        final end = (start + perPage).clamp(0, filtered.length);
        final slice = start >= filtered.length ? <UserModel>[] : filtered.sublist(start, end);
        return ApiResult(success: true, data: (items: slice, page: page, perPage: perPage, total: filtered.length));
      }

      return ApiResult(success: true, data: (items: all, page: extracted.page, perPage: extracted.perPage, total: extracted.total));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return ApiResult(success: false, message: 'Tu backend no tiene el endpoint /api/roles/$roleId/usuarios');
      }
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<UserModel>> createUser(Map<String, dynamic> payload) async {
    try {
      final res = await _dio.post('/api/usuarios', data: payload);
      final json = res.data;
      if (json is Map<String, dynamic>) {
        final d = json['data'];
        if (d is Map) {
          return ApiResult(success: true, message: json['message']?.toString(), data: UserModel.fromJson(Map<String, dynamic>.from(d)));
        }
      }
      return ApiResult(success: true, message: 'Usuario creado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<UserModel>> updateUser(int id, Map<String, dynamic> payload) async {
    try {
      final res = await _dio.put('/api/usuarios/$id', data: payload);
      final json = res.data;
      if (json is Map<String, dynamic>) {
        final d = json['data'];
        if (d is Map) {
          return ApiResult(success: true, message: json['message']?.toString(), data: UserModel.fromJson(Map<String, dynamic>.from(d)));
        }
      }
      return ApiResult(success: true, message: 'Usuario actualizado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<void>> deleteUser(int id) async {
    try {
      final res = await _dio.delete('/api/usuarios/$id');
      final json = res.data;
      if (json is Map<String, dynamic>) {
        return ApiResult(success: json['success'] == true, message: json['message']?.toString());
      }
      return ApiResult(success: true, message: 'Usuario eliminado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<List<RoleModel>>> getUserRoles(int userId) async {
    try {
      final res = await _dio.get('/api/usuarios/$userId/roles');
      final list = _extractList(res.data);
      final roles = list
          .whereType<Map>()
          .map((e) => RoleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return ApiResult(success: true, data: roles);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<void>> syncUserRoles({required int userId, required List<dynamic> roles}) async {
    try {
      try {
        final res = await _dio.post('/api/usuarios/$userId/roles/sync', data: {'roles': roles});
        final json = res.data;
        if (json is Map<String, dynamic>) {
          return ApiResult(success: json['success'] == true, message: json['message']?.toString());
        }
        return ApiResult(success: true, message: 'Roles sincronizados');
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          final res = await _dio.put('/api/usuarios/$userId/roles', data: {'role_ids': roles});
          final json = res.data;
          if (json is Map<String, dynamic>) {
            return ApiResult(success: json['success'] == true, message: json['message']?.toString());
          }
          return ApiResult(success: true, message: 'Roles sincronizados');
        }
        rethrow;
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }
}
