import 'package:dio/dio.dart';
import '../../../core/utils/api_result.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  /// Extrae el token de múltiples formatos posibles.
  ///
  /// Soporta los formatos comunes:
  /// - { token: "..." }
  /// - { access_token: "..." }
  /// - { data: { token: "..." } }
  /// - { data: { access_token: "..." } }
  String? _extractToken(dynamic json) {
    if (json is! Map) return null;

    final t1 = json['token'];
    if (t1 != null && t1.toString().isNotEmpty) return t1.toString();

    final t2 = json['access_token'];
    if (t2 != null && t2.toString().isNotEmpty) return t2.toString();

    final data = json['data'];
    if (data is Map) {
      final t3 = data['token'];
      if (t3 != null && t3.toString().isNotEmpty) return t3.toString();

      final t4 = data['access_token'];
      if (t4 != null && t4.toString().isNotEmpty) return t4.toString();
    }

    return null;
  }

  Future<ApiResult<dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult(
          success: false,
          message: 'Respuesta inválida del servidor',
        );
      }

      final token = _extractToken(data);

      if (token == null || token.isEmpty) {
        return ApiResult(
          success: false,
          message: 'Token no recibido',
          // Para depurar rápido en UI si algo vuelve a fallar
          data: data.toString(),
        );
      }

      return ApiResult(
        success: true,
        message: data['message']?.toString(),
        data: token,
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;

      // 401/422 suelen ser credenciales inválidas en Laravel.
      if (status == 401 || status == 422) {
        return ApiResult(success: false, message: 'INVALID_CREDENTIALS');
      }

      // Si el backend devolvió un ApiResult compatible, lo respetamos.
      if (data is Map<String, dynamic>) {
        final parsed = ApiResult.fromJson(data);
        // Si por alguna razón viene sin mensaje, damos uno útil.
        return parsed.message == null || parsed.message!.trim().isEmpty
            ? ApiResult(
                success: false,
                message: 'No se pudo conectar al servidor',
              )
            : parsed;
      }

      // Timeouts / red / CORS
      final msg =
          e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.receiveTimeout
          ? 'Tiempo de espera agotado. Verificá tu conexión y la URL del servidor.'
          : (e.message ?? 'No se pudo conectar al servidor');
      return ApiResult(success: false, message: msg);
    } catch (e) {
      return ApiResult(success: false, message: e.toString());
    }
  }

  /// Registro (alineado con tu backend Laravel)
  Future<ApiResult<Map<String, dynamic>>> register({
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await _dio.post('/api/auth/register', data: payload);
      final json = response.data;
      if (json is Map<String, dynamic>) {
        return ApiResult(
          success: true,
          message: json['message']?.toString(),
          data: json,
        );
      }
      return ApiResult(
        success: false,
        message: 'Respuesta inválida del servidor',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    }
  }

  /// Perfil del usuario autenticado
  Future<ApiResult<Map<String, dynamic>>> profile() async {
    try {
      final response = await _dio.get('/api/auth/profile');
      final json = response.data;
      if (json is Map<String, dynamic>) {
        return ApiResult(
          success: true,
          message: json['message']?.toString(),
          data: json,
        );
      }
      return ApiResult(
        success: false,
        message: 'Respuesta inválida del servidor',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    }
  }

  /// Logout
  Future<ApiResult<void>> logout() async {
    try {
      final response = await _dio.post('/api/auth/logout');
      final json = response.data;
      if (json is Map<String, dynamic>) {
        return ApiResult(success: true, message: json['message']?.toString());
      }
      return ApiResult(success: true);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiResult.fromJson(data);
      }
      return ApiResult(success: false, message: e.message);
    }
  }
}
