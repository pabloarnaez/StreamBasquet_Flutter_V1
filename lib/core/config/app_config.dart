import 'environment.dart';

/// Representa la configuración centralizada de la app para un entorno.
class AppConfig {
  /// Crea una configuración de la app.
  const AppConfig({
    required this.appName,
    required this.environment,
    required this.apiBaseUrl,
    this.enableLogs = true,
    this.enableCrashlytics = false,
  });

  /// Nombre visible de la aplicación.
  final String appName;

  /// Entorno activo.
  final Environment environment;

  /// URL base de la API.
  final String apiBaseUrl;

  /// Activa logs de depuración.
  final bool enableLogs;

  /// Activa el reporte de crashlytics.
  final bool enableCrashlytics;

  /// Devuelve la instancia actual cargada desde el entorno de compilación.
  static AppConfig get current => _fromEnvironment(
    const String.fromEnvironment('ENV', defaultValue: 'development'),
  );

  /// Construye una configuración a partir del valor del entorno.
  static AppConfig _fromEnvironment(String value) {
    final environment = EnvironmentX.fromValue(value);

    switch (environment) {
      case Environment.production:
        return const AppConfig(
          appName: 'Stream Básquet',
          environment: Environment.production,
          apiBaseUrl: 'https://api.streambasquet.com',
          enableLogs: false,
          enableCrashlytics: true,
        );
      case Environment.staging:
        return const AppConfig(
          appName: 'Stream Básquet',
          environment: Environment.staging,
          apiBaseUrl: 'https://staging.api.streambasquet.com',
          enableLogs: true,
          enableCrashlytics: false,
        );
      case Environment.development:
        return const AppConfig(
          appName: 'Stream Básquet',
          environment: Environment.development,
          apiBaseUrl: 'https://dev.api.streambasquet.com',
          enableLogs: true,
          enableCrashlytics: false,
        );
    }
  }
}
