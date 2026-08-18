import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Página de error de navegación.
///
/// Cubre rutas desconocidas (404) y errores inesperados de inicialización o
/// navegación sin exponer stack traces al usuario. En web también es el estado
/// visible para deep links inválidos.
class AppErrorPage extends StatelessWidget {
  const AppErrorPage({super.key, this.error});

  /// Error de navegación reportado por GoRouter (opcional).
  final Object? error;

  bool get _isUnknownRoute {
    if (error == null) {
      return true;
    }
    final message = error.toString();
    return error is GoException ||
        message.contains('no match') ||
        message.contains('not found');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isUnknownRoute ? Icons.route_outlined : Icons.error_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  _isUnknownRoute ? 'Página no encontrada' : 'Algo salió mal',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isUnknownRoute
                      ? 'La dirección solicitada no existe o no está disponible.'
                      : 'Ocurrió un error inesperado. Inténtalo de nuevo.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.tonalIcon(
                  onPressed: () => context.go(AppRoutes.splash),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
