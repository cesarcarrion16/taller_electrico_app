import 'package:dio/dio.dart';
import '../../../core/utils/api_result.dart';
import '../domain/cliente.dart';

class ClienteRepository {
  final Dio _dio;
  ClienteRepository(this._dio);

  List<Cliente> _parseList(dynamic json) {
    if (json is! Map) return const [];
    final data = json['data'];
    if (data is List) {
      return data.whereType<Map>().map((e) => Cliente.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return const [];
  }

  Cliente? _parseOne(dynamic json) {
    if (json is! Map) return null;
    final data = json['data'];
    if (data is Map) {
      return Cliente.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<ApiResult<List<Cliente>>> list() async {
    try {
      final res = await _dio.get('/api/clientes');
      final json = res.data;
      return ApiResult(
        success: true,
        message: (json is Map) ? json['message']?.toString() : null,
        data: _parseList(json),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final base = ApiResult.fromJson(data);
        return ApiResult(success: false, message: base.message, data: const []);
      }
      return ApiResult(success: false, message: e.message, data: const []);
    }
  }

  Future<ApiResult<Cliente?>> create(Cliente payload) async {
    try {
      final res = await _dio.post('/api/clientes', data: payload.toPayload());
      final json = res.data;
      return ApiResult(
        success: true,
        message: (json is Map) ? json['message']?.toString() : null,
        data: _parseOne(json),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<Cliente?>> update(int id, Cliente payload) async {
    try {
      final res = await _dio.put('/api/clientes/$id', data: payload.toPayload());
      final json = res.data;
      return ApiResult(
        success: true,
        message: (json is Map) ? json['message']?.toString() : null,
        data: _parseOne(json),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }

  Future<ApiResult<void>> delete(int id) async {
    try {
      final res = await _dio.delete('/api/clientes/$id');
      final json = res.data;
      if (json is Map<String, dynamic>) return ApiResult.fromJson(json);
      return ApiResult(success: true, message: 'Cliente eliminado');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) return ApiResult.fromJson(data);
      return ApiResult(success: false, message: e.message);
    }
  }
}
