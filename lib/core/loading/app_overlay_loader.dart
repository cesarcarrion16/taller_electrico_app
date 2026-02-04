import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../navigation/root_navigator_key.dart';

/// Loader global basado en OverlayEntry (navigation-safe).
///
/// - No usa Provider/Riverpod/notifyListeners.
/// - Es seguro en Web incluso cuando una pantalla se desmonta durante un pop.
/// - Soporta múltiples requests concurrentes con contador interno.
class AppOverlayLoader {
  AppOverlayLoader._();

  static int _count = 0;
  static OverlayEntry? _entry;
  static String _message = 'Cargando…';

  static bool get isShowing => _entry != null;

  static void show({String message = 'Cargando…'}) {
    _message = message;
    _count++;

    // Evita insertar el overlay durante un frame en medio de navegación.
    _schedule(() {
      if (_entry != null) {
        // Ya existe; solo actualizamos mensaje con rebuild.
        _entry!.markNeedsBuild();
        return;
      }

      final overlay = rootNavigatorKey.currentState?.overlay;
      if (overlay == null) return;

      _entry = OverlayEntry(
        builder: (context) {
          final theme = Theme.of(context);
          return AbsorbPointer(
            absorbing: true,
            child: Material(
              color: Colors.black.withOpacity(0.15),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(blurRadius: 20, offset: Offset(0, 10)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.6),
                      ),
                      const SizedBox(width: 12),
                      Text(_message, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );

      overlay.insert(_entry!);
    });
  }

  static void hide() {
    if (_count > 0) _count--;
    if (_count > 0) return;

    _schedule(() {
      _entry?.remove();
      _entry = null;
    });
  }

  static void reset() {
    _count = 0;
    _schedule(() {
      _entry?.remove();
      _entry = null;
    });
  }

  static void _schedule(VoidCallback fn) {
    // En Web es común que callbacks se disparen en microtasks durante transiciones.
    // Programamos al próximo frame si estamos dentro de build/layout/paint.
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle || phase == SchedulerPhase.postFrameCallbacks) {
      scheduleMicrotask(fn);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => fn());
    }
  }
}
