import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'network/dio_client.dart';
import 'storage/token_storage_impl.dart';

final storageProvider = Provider<TokenStorageImpl>((ref) => TokenStorageImpl());

final baseUrlProvider = Provider<String>((ref) {
  return Env.baseUrl;
});

final dioProvider = Provider((ref) {
  final baseUrl = ref.watch(baseUrlProvider);
  final storage = ref.watch(storageProvider);
  return DioClient(baseUrl: baseUrl, storage: storage).dio;
});
