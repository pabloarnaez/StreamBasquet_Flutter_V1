import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/core/auth_clock.dart';
import '../../data/datasources/auth_data_source.dart';
import '../../data/datasources/memory/memory_auth_datasource.dart';
import '../../data/datasources/supabase/remote_auth_client.dart';
import '../../data/datasources/supabase/supabase_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

/// Reloj inyectable para el datasource de memoria.
final authClockProvider = Provider<AuthClock>((ref) => systemAuthClock);

/// Datasource de autenticación en memoria (entorno local y tests).
final memoryAuthDatasourceProvider = Provider<MemoryAuthDatasource>((ref) {
  return MemoryAuthDatasource(now: ref.watch(authClockProvider));
});

/// Cliente remoto de autenticación (Supabase). Se inyecta cuando esté
/// disponible; en entornos sin configuración remota permanece sin uso.
final remoteAuthClientProvider = Provider<RemoteAuthClient>((ref) {
  throw UnimplementedError(
    'remoteAuthClientProvider debe ser sobrescrito con la integración de Supabase',
  );
});

/// Datasource remoto de autenticación.
final supabaseAuthDatasourceProvider = Provider<SupabaseAuthDatasource>((ref) {
  return SupabaseAuthDatasource(
    client: ref.watch(remoteAuthClientProvider),
    now: ref.watch(authClockProvider),
  );
});

/// Datasource activo de autenticación. Por defecto usa memoria.
final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  return ref.watch(memoryAuthDatasourceProvider);
});

/// Repositorio de autenticación.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDataSourceProvider));
});
