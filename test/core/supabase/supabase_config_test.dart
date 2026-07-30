import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/supabase/supabase_config.dart';

void main() {
  group('SupabaseConfig', () {
    test('devuelve valores por defecto cuando no hay variables de entorno', () {
      expect(SupabaseConfig.supabaseUrl, 'https://your-project.supabase.co');
      expect(SupabaseConfig.supabaseAnonKey, 'your-anon-key-here');
      expect(SupabaseConfig.apiTimeoutSeconds, 30);
      expect(SupabaseConfig.apiRetryCount, 3);
    });

    test('hasValidConfig es false con valores por defecto', () {
      expect(SupabaseConfig.hasValidConfig, isFalse);
    });

    test('isDevelopment es true por defecto', () {
      expect(SupabaseConfig.isDevelopment, isTrue);
    });

    test('isProduction es false por defecto', () {
      expect(SupabaseConfig.isProduction, isFalse);
    });

    test('enableRemoteSync es true por defecto', () {
      expect(SupabaseConfig.enableRemoteSync, isTrue);
    });

    test('enableAuditLogging es true por defecto', () {
      expect(SupabaseConfig.enableAuditLogging, isTrue);
    });
  });
}
