/// Define los ambientes soportados por la aplicación.
enum Environment {
  /// Entorno local de desarrollo.
  development,

  /// Entorno de pruebas previo a producción.
  staging,

  /// Entorno productivo.
  production,
}

/// Extensiones útiles para trabajar con [Environment].
extension EnvironmentX on Environment {
  /// Obtiene el valor textual del entorno.
  String get value {
    switch (this) {
      case Environment.development:
        return 'development';
      case Environment.staging:
        return 'staging';
      case Environment.production:
        return 'production';
    }
  }

  /// Convierte un valor de cadena en un [Environment].
  static Environment fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'production':
      case 'prod':
        return Environment.production;
      case 'staging':
      case 'stage':
        return Environment.staging;
      default:
        return Environment.development;
    }
  }
}
