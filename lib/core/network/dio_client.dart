import 'package:dio/dio.dart';
import '../storage/token_storage.dart';

class DioClient {
  final Dio dio;

  DioClient({required String baseUrl, required TokenStorage storage})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          // Login/Logout no deberían "colgarse" demasiado en UI.
          // Si el backend tarda más, es mejor fallar rápido y mostrar el mensaje.
          // Ajuste: suficientemente corto para no “congelar” la UI,
          // pero no tan agresivo como para cortar logins válidos en redes lentas.
          connectTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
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
          handler.next(options);
        },
        onError: (e, handler) {
          // Aquí podríamos manejar 401 de forma centralizada en el futuro.
          handler.next(e);
        },
      ),
    );
  }
}
