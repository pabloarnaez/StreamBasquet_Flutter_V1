import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Provides the Supabase client instance.
///
/// Uses environment-based configuration from [SupabaseConfig].
/// The actual supabase_flutter import is commented out until
/// the dependency is added to pubspec.yaml in a future sprint.
class SupabaseClientProvider {
  SupabaseClientProvider._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    if (!SupabaseConfig.hasValidConfig) {
      debugPrint(
        '[Supabase] Configuración no disponible. '
        'Usando datasources en memoria.',
      );
      _initialized = true;
      return;
    }
    // await Supabase.initialize(
    //   url: SupabaseConfig.supabaseUrl,
    //   anonKey: SupabaseConfig.supabaseAnonKey,
    // );
    _initialized = true;
  }

  // static SupabaseClient get client => Supabase.instance.client;

  static bool get isAvailable => _initialized && SupabaseConfig.hasValidConfig;
}

final supabaseInitializedProvider = Provider<bool>((ref) {
  return SupabaseClientProvider.isAvailable;
});
