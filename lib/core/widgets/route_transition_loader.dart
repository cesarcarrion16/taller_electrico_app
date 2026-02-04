import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Loader "fresco" para transiciones entre pantallas.
/// Se usa como overlay (semi-transparente) sobre la vista actual.
class RouteTransitionLoader extends StatefulWidget {
  const RouteTransitionLoader({super.key});

  @override
  State<RouteTransitionLoader> createState() => _RouteTransitionLoaderState();
}

class _RouteTransitionLoaderState extends State<RouteTransitionLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.black.withOpacity(0.30),
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          constraints: const BoxConstraints(maxWidth: 320),
          decoration: BoxDecoration(
            color: scheme.surface.withOpacity(0.96),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                blurRadius: 18,
                spreadRadius: 2,
                color: Colors.black.withOpacity(0.18),
              ),
            ],
            border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final a = _c.value * 2 * math.pi;
                  return Transform.rotate(
                    angle: a,
                    child: Icon(
                      Icons.settings_suggest_rounded,
                      size: 28,
                      color: scheme.primary,
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cargando…',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Preparando la pantalla',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
