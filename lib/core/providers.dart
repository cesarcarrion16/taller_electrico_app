import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'network/dio_client.dart';
import 'storage/secure_storage_service.dart';

final storageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final baseUrlProvider = Provider<String>((ref) {
  if (kIsWeb) return Env.baseUrl;
  return Env.baseUrl;
});

final dioProvider = Provider((ref) {
  final baseUrl = ref.watch(baseUrlProvider);
  final storage = ref.watch(storageProvider);
  return DioClient(baseUrl: baseUrl, storage: storage).dio;
});
