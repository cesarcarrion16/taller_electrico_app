import 'package:flutter/material.dart';

/// Diálogos estándar de la app.
///
/// - Centrados
/// - Más grandes en desktop/web
/// - Un botón "Aceptar" para alertas
class AppDialogs {
  static double _dialogWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // En móvil usamos casi todo el ancho; en desktop lo limitamos.
    if (w < 600) return w * 0.92;
    if (w < 1024) return 520;
    return 620;
  }

  static Future<void> alert(
    BuildContext context, {
    String title = 'Aviso',
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _dialogWidth(dialogContext),
            maxWidth: _dialogWidth(dialogContext),
          ),
          child: Text(message),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  static Future<bool> confirm(
    BuildContext context, {
    String title = 'Confirmar',
    required String message,
    String cancelText = 'Cancelar',
    String okText = 'Aceptar',
  }) async {
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _dialogWidth(dialogContext),
            maxWidth: _dialogWidth(dialogContext),
          ),
          child: Text(message),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelText),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(okText),
          ),
        ],
      ),
    );
    return res == true;
  }
}
