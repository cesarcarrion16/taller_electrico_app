import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../storage/token_storage.dart';

class DioClient {
  final Dio dio;

  DioClient({required String baseUrl, required TokenStorage storage})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          // ✅ En web las conexiones/local API pueden tardar más (CORS/proxy/dev).
          // Subimos timeouts para evitar abortos a los 15s.
          connectTimeout: const Duration(seconds: 45),
          // ⚠️ dio_web_adapter no permite sendTimeout en requests sin body (GET).
          // Lo dejamos desactivado en Web.
          sendTimeout: kIsWeb ? null : const Duration(seconds: 45),
          receiveTimeout: const Duration(seconds: 45),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // ✅ Útil para depurar (ver URL real)
          if (kDebugMode) {
            // ignore: avoid_print
            print('➡️ ${options.method} ${options.uri}');
          }

          handler.next(options);
        },
        onError: (e, handler) {
          if (kDebugMode) {
            // ignore: avoid_print
            print('❌ Dio error: ${e.type} ${e.message}');
            // ignore: avoid_print
            print('❌ URL: ${e.requestOptions.uri}');
            // ignore: avoid_print
            print('❌ Status: ${e.response?.statusCode}');
          }
          handler.next(e);
        },
      ),
    );
  }

  /// ✅ Helper para que AuthController muestre el mensaje correcto.
  static String friendlyError(Object err) {
    if (err is DioException) {
      // Web CORS / blocked suele caer aquí
      final msg = (err.message ?? '').toLowerCase();
      if (kIsWeb &&
          (msg.contains('xmlhttprequest') ||
              msg.contains('network error') ||
              err.type == DioExceptionType.connectionError)) {
        return 'No se pudo conectar al servidor (CORS). Verificá la configuración CORS en Laravel y que el API esté accesible.';
      }

      switch (err.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Tiempo de espera agotado. Verificá tu conexión y la URL del servidor.';
        case DioExceptionType.badResponse:
          final code = err.response?.statusCode;
          if (code == 401 || code == 422) {
            return 'Error: correo o contraseña incorrectos';
          }
          return 'Error del servidor (${code ?? "-"})';
        default:
          return 'Error de conexión. Intentá de nuevo.';
      }
    }
    return 'Error inesperado. Intentá de nuevo.';
  }
}
