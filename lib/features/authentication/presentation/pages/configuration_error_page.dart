import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Página mostrada cuando el backend remoto no está disponible o mal
/// configurado en un entorno que lo exige (producción).
///
/// Representa el estado explícito de "backend/config error" del bootstrap:
/// la app falla de forma controlada y no degrada silenciosamente a memoria
/// cuando el entorno requiere Supabase.
class ConfigurationErrorPage extends StatelessWidget {
  const ConfigurationErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Servicio no disponible',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'La configuración del servidor no está disponible. '
                  'Contactá al administrador del sistema.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
