import 'app_config.dart';
import 'environment.dart';

/// Configuración base para el flavor de desarrollo.
class DevelopmentConfig extends AppConfig {
  /// Crea la configuración de desarrollo.
  const DevelopmentConfig()
      : super(
          appName: 'Stream Básquet',
          environment: Environment.development,
          apiBaseUrl: 'https://dev.api.streambasquet.com',
          enableLogs: true,
          enableCrashlytics: false,
        );
}

/// Configuración base para el flavor de staging.
class StagingConfig extends AppConfig {
  /// Crea la configuración de staging.
  const StagingConfig()
      : super(
          appName: 'Stream Básquet',
          environment: Environment.staging,
          apiBaseUrl: 'https://staging.api.streambasquet.com',
          enableLogs: true,
          enableCrashlytics: false,
        );
}

/// Configuración base para el flavor de producción.
class ProductionConfig extends AppConfig {
  /// Crea la configuración de producción.
  const ProductionConfig()
      : super(
          appName: 'Stream Básquet',
          environment: Environment.production,
          apiBaseUrl: 'https://api.streambasquet.com',
          enableLogs: false,
          enableCrashlytics: true,
        );
}
