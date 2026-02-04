import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navegación centralizada para que Drawer y Dashboard hagan exactamente lo mismo.
///
/// - Cierra el Drawer si está abierto.
/// - (Opcional) ejecuta una precarga antes de navegar.
/// - Fuerza el “reset” del módulo agregando un query param `r=` con timestamp.
///   Esto hace que el route cambie y el Page key sea distinto (ver router.dart),
///   reconstruyendo el módulo desde 0 cuando se vuelve a abrir.
Future<void> goModule(
  BuildContext context,
  String path, {
  Future<void> Function()? preload,
  VoidCallback? invalidate,
}) async {
  // Capturamos el router ANTES de cerrar el Drawer, porque el context del Drawer
  // puede desmontarse al hacer pop() y entonces no navegar.
  final router = GoRouter.of(context);

  // Cierra drawer si está abierto.
  if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
    Navigator.of(context).pop();
    // Espera a que el Drawer cierre para evitar que el pop interfiera.
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  // Invalida estado del módulo (resetea controllers/providers) antes de cargar.
  invalidate?.call();

  // Precarga (la UI muestra overlay global porque Dio interceptor enciende loader).
  if (preload != null) {
    await preload();
  }

  // Navega (sin hacks de query params). El “reset” lo hacemos invalidando estado.
  router.go(path);
}
