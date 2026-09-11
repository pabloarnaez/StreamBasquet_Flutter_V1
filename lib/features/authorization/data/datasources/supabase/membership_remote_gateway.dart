/// Puerto remoto necesario para conectar membresías con Supabase.
///
/// Define el contrato del gateway de membresías sin depender del SDK. La
/// implementación concreta se inyecta desde infraestructura.
abstract interface class MembershipRemoteGateway {
  /// Devuelve las filas de membresía del [userId] (con RLS del lado servidor).
  Future<List<Map<String, dynamic>>> selectByUser(String userId);
}
