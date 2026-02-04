import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'config/env.dart';
import 'network/dio_client.dart';
import 'loading/app_overlay_loader.dart';
import 'storage/token_storage_impl.dart';

final storageProvider = Provider<TokenStorageImpl>((ref) => TokenStorageImpl());

final baseUrlProvider = Provider<String>((ref) {
  return Env.baseUrl;
});


final dioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(baseUrlProvider);
  final storage = ref.watch(storageProvider);

  final dio = DioClient(baseUrl: baseUrl, storage: storage).dio;

  // Loader automático (navigation-safe): overlay puro, sin notifyListeners.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        AppOverlayLoader.show();
        handler.next(options);
      },
      onResponse: (response, handler) {
        handler.next(response);
        AppOverlayLoader.hide();
      },
      onError: (e, handler) {
        handler.next(e);
        AppOverlayLoader.hide();
      },
    ),
  );

  ref.onDispose(() {
    try { dio.close(force: true); } catch (_) {}
  });

  return dio;
});
