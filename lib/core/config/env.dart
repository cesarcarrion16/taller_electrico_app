import 'package:flutter/foundation.dart';

class Env {
  /// Configurable con:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080
  static String get baseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.trim().isNotEmpty) return defined.trim();

    // Defaults pensados para desarrollo local
    if (kIsWeb) return 'http://127.0.0.1:8080';
    // Android emulator
    return 'http://10.0.2.2:8080';
  }
}
