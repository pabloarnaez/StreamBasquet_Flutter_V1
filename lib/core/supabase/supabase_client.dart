import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Estado de inicialización del backend remoto.
enum SupabaseInitStatus {
  /// La inicialización aún no se ejecutó.
  notInitialized,

  /// Cliente Supabase disponible y operativo.
  available,

  /// No hay configuración remota válida: se usan datasources en memoria.
  unavailable,

  /// Ocurrió un error al inicializar el cliente remoto.
  failed,
}

/// Provides the Supabase client instance.
///
/// Uses environment-based configuration from [SupabaseConfig]. La
/// inicialización es idempotente y nunca lanza en ausencia de configuración:
/// en ese caso la app degrada a datasources en memoria (desarrollo o tests) o
/// deriva a la página de error de configuración cuando el entorno lo exige.
class SupabaseClientProvider {
  SupabaseClientProvider._();

  static bool _initialized = false;
  static SupabaseInitStatus _status = SupabaseInitStatus.notInitialized;
  static String? _initError;

  static SupabaseInitStatus get status => _status;

  static bool get isInitialized => _initialized;

  static bool get isAvailable => _status == SupabaseInitStatus.available;

  static String? get initError => _initError;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    if (!SupabaseConfig.hasValidConfig) {
      _status = SupabaseInitStatus.unavailable;
      debugPrint(
        '[Supabase] Configuración no disponible. '
        'Usando datasources en memoria.',
      );
      return;
    }
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _status = SupabaseInitStatus.available;
    } catch (error) {
      _status = SupabaseInitStatus.failed;
      _initError = error.toString();
      debugPrint('[Supabase] Error al inicializar: $_initError');
    }
  }

  static SupabaseClient get client {
    if (!isAvailable) {
      throw StateError('SupabaseClientProvider no está disponible.');
    }
    return Supabase.instance.client;
  }
}

/// Estado del backend desde el punto de vista de la app.
enum AppBackendStatus {
  /// Backend remoto disponible.
  healthy,

  /// Sin configuración remota, usando memoria. Permitido en desarrollo/tests.
  degraded,

  /// El backend remoto no está disponible y el entorno lo requiere.
  error,
}

/// Determina el estado de backend consumido por los guards del router.
final appBackendStatusProvider = Provider<AppBackendStatus>((ref) {
  switch (SupabaseClientProvider.status) {
    case SupabaseInitStatus.available:
      return AppBackendStatus.healthy;
    case SupabaseInitStatus.failed:
      return AppBackendStatus.error;
    case SupabaseInitStatus.notInitialized:
    case SupabaseInitStatus.unavailable:
      return SupabaseConfig.isProduction
          ? AppBackendStatus.error
          : AppBackendStatus.degraded;
  }
});

final supabaseInitializedProvider = Provider<bool>((ref) {
  return SupabaseClientProvider.isAvailable;
});
