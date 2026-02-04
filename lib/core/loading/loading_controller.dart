import 'package:flutter/foundation.dart';

/// Controla un overlay de carga global.
///
/// - Usa un contador para soportar múltiples requests concurrentes.
/// - La UI solo observa [isLoading].
class LoadingController extends ChangeNotifier {
  int _count = 0;

  bool get isLoading => _count > 0;

  void show() {
    _count++;
    notifyListeners();
  }

  void hide() {
    if (_count > 0) _count--;
    notifyListeners();
  }

  void reset() {
    _count = 0;
    notifyListeners();
  }
}
