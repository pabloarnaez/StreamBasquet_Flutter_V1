import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_client.dart';
import '../../data/core/auth_clock.dart';
import '../../data/datasources/auth_data_source.dart';
import '../../data/datasources/memory/memory_auth_datasource.dart';
import '../../data/datasources/supabase/remote_auth_client.dart';
import '../../data/datasources/supabase/supabase_auth_client.dart';
import '../../data/datasources/supabase/supabase_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

/// Reloj inyectable para el datasource de memoria.
final authClockProvider = Provider<AuthClock>((ref) => systemAuthClock);

/// Datasource de autenticación en memoria (entorno local y tests).
final memoryAuthDatasourceProvider = Provider<MemoryAuthDatasource>((ref) {
  return MemoryAuthDatasource(now: ref.watch(authClockProvider));
});

/// Datasource remoto de autenticación (Supabase).
///
/// Se inyecta solo cuando el cliente Supabase está operativo; en entornos sin
/// configuración remota la app degrada a memoria.
final remoteAuthClientProvider = Provider<RemoteAuthClient>((ref) {
  if (!SupabaseClientProvider.isAvailable) {
    throw StateError('Supabase no está disponible.');
  }
  return SupabaseAuthClient(SupabaseClientProvider.client);
});

/// Datasource remoto de autenticación.
final supabaseAuthDatasourceProvider = Provider<SupabaseAuthDatasource>((ref) {
  return SupabaseAuthDatasource(
    client: ref.watch(remoteAuthClientProvider),
    now: ref.watch(authClockProvider),
  );
});

/// Datasource activo de autenticación.
///
/// Prefiere Supabase cuando el backend está disponible y cae a memoria en
/// desarrollo/tests. En producción sin configuración la app deriva a la
/// página de error de configuración antes de autenticar.
final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  if (SupabaseClientProvider.isAvailable) {
    return ref.watch(supabaseAuthDatasourceProvider);
  }
  return ref.watch(memoryAuthDatasourceProvider);
});

/// Repositorio de autenticación.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDataSourceProvider));
});
