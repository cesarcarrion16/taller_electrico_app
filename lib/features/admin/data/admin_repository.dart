import 'package:dio/dio.dart';

import '../domain/admin_models.dart';

class AdminRepository {
  AdminRepository(this._dio);

  final Dio _dio;

  static List<dynamic> _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      final data = body['data'];
      if (data is List) return data;
      // En caso de paginación futura: data.data
      if (data is Map<String, dynamic> && data['data'] is List) {
        return data['data'] as List;
      }
    }
    if (body is List) return body;
    return const [];
  }

  Future<List<AdminUser>> fetchUsuarios() async {
    final resp = await _dio.get('/api/usuarios');
    final items = _extractData(resp.data);
    return items
        .whereType<Map>()
        .map((e) => AdminUser.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<AdminUser> createUsuario(Map<String, dynamic> payload) async {
    final resp = await _dio.post('/api/usuarios', data: payload);
    final data = resp.data is Map<String, dynamic>
        ? (resp.data['data'] ?? resp.data)
        : resp.data;
    if (data is Map) {
      return AdminUser.fromJson(Map<String, dynamic>.from(data));
    }
    // Si el backend no devuelve el usuario, refrescamos la lista por fuera.
    return AdminUser(id: 0);
  }

  Future<AdminUser> updateUsuario(int id, Map<String, dynamic> payload) async {
    final resp = await _dio.put('/api/usuarios/$id', data: payload);
    final data = resp.data is Map<String, dynamic>
        ? (resp.data['data'] ?? resp.data)
        : resp.data;
    if (data is Map) {
      return AdminUser.fromJson(Map<String, dynamic>.from(data));
    }
    return AdminUser(id: id);
  }

  Future<void> deleteUsuario(int id) async {
    await _dio.delete('/api/usuarios/$id');
  }

  Future<List<AdminRole>> fetchRoles() async {
    final resp = await _dio.get('/api/roles');
    final items = _extractData(resp.data);
    return items
        .whereType<Map>()
        .map((e) => AdminRole.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<AdminPermission>> fetchPermisos() async {
    final resp = await _dio.get('/api/permisos');
    final items = _extractData(resp.data);
    return items
        .whereType<Map>()
        .map((e) => AdminPermission.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
