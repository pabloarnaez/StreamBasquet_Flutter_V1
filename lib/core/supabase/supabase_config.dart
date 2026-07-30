class SupabaseConfig {
  SupabaseConfig._();

  static String get supabaseUrl =>
      const String.fromEnvironment('SUPABASE_URL',
          defaultValue: 'https://your-project.supabase.co');

  static String get supabaseAnonKey =>
      const String.fromEnvironment('SUPABASE_ANON_KEY',
          defaultValue: 'your-anon-key-here');

  static String get supabaseServiceRoleKey =>
      const String.fromEnvironment('SUPABASE_SERVICE_ROLE_KEY',
          defaultValue: 'your-service-role-key-here');

  static String get appEnv =>
      const String.fromEnvironment('APP_ENV', defaultValue: 'development');

  static int get apiTimeoutSeconds =>
      int.tryParse(
          const String.fromEnvironment('API_TIMEOUT_SECONDS',
              defaultValue: '30')) ??
      30;

  static int get apiRetryCount =>
      int.tryParse(
          const String.fromEnvironment('API_RETRY_COUNT',
              defaultValue: '3')) ??
      3;

  static bool get isDevelopment => appEnv == 'development';
  static bool get isProduction => appEnv == 'production';

  static bool get enableRemoteSync =>
      const bool.fromEnvironment('ENABLE_REMOTE_SYNC', defaultValue: true);

  static bool get enableAuditLogging =>
      const bool.fromEnvironment('ENABLE_AUDIT_LOGGING', defaultValue: true);

  static bool get hasValidConfig =>
      supabaseUrl.isNotEmpty &&
      supabaseUrl != 'https://your-project.supabase.co' &&
      supabaseAnonKey.isNotEmpty &&
      supabaseAnonKey != 'your-anon-key-here';
}
