import 'package:dio/dio.dart';

import '../../../core/utils/api_result.dart';
import '../domain/cliente.dart';

class ClientesRepository {
  final Dio _dio;

  ClientesRepository(this._dio);

  List<Cliente> _extractList(dynamic json) {
    // Soporta formatos:
    // - {data: [...]}
    // - {data: {data: [...]}} (Laravel paginator)
    // - [...] directo
    dynamic data = json;
    if (data is Map && data['data'] != null) {
      data = data['data'];
    }
    if (data is Map && data['data'] != null) {
      data = data['data'];
    }

    if (data is List) {
      return data
          .map((e) => Cliente.fromJson(e))
          .where((c) => c.id != 0 || c.nombre.isNotEmpty)
          .toList();
    }
    return <Cliente>[];
  }

  int? _extractLastPage(dynamic json) {
    // Laravel paginator: {data: {current_page, last_page, ...}}
    dynamic data = json;
    if (data is Map && data['data'] != null) data = data['data'];
    if (data is Map) {
      final lp = data['last_page'];
      if (lp is int) return lp;
      return int.tryParse(lp?.toString() ?? '');
    }
    return null;
  }

  Future<ApiResult<List<Cliente>>> list({
    String search = '',
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final resp = await _dio.get(
        '/api/clientes',
        queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
          'page': page,
          'per_page': perPage,
        },
      );

      final items = _extractList(resp.data);
      final lastPage = _extractLastPage(resp.data);

      return ApiResult(
        success: true,
        data: items,
        message: lastPage?.toString(),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    } catch (e) {
      return ApiResult(success: false, message: e.toString());
    }
  }

  Future<ApiResult<Cliente>> create(Cliente c) async {
    try {
      final resp = await _dio.post('/api/clientes', data: c.toPayload());
      final body = resp.data;
      // Soporta {data: {...}}
      dynamic raw = body;
      if (raw is Map && raw['data'] != null) raw = raw['data'];
      return ApiResult(success: true, data: Cliente.fromJson(raw));
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    } catch (e) {
      return ApiResult(success: false, message: e.toString());
    }
  }

  Future<ApiResult<Cliente>> update(Cliente c) async {
    try {
      final resp = await _dio.put('/api/clientes/${c.id}', data: c.toPayload());
      dynamic raw = resp.data;
      if (raw is Map && raw['data'] != null) raw = raw['data'];
      return ApiResult(success: true, data: Cliente.fromJson(raw));
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    } catch (e) {
      return ApiResult(success: false, message: e.toString());
    }
  }

  Future<ApiResult<void>> delete(int id) async {
    try {
      await _dio.delete('/api/clientes/$id');
      return ApiResult(success: true);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    } catch (e) {
      return ApiResult(success: false, message: e.toString());
    }
  }
}
